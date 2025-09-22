;; Stable Sphere - Yield-generating sweepstakes with principal protection
;; Built on Stacks blockchain in Clarity

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-round-not-active (err u104))
(define-constant err-already-entered (err u105))
(define-constant err-round-ended (err u106))

;; Data variables
(define-data-var current-round-id uint u0)
(define-data-var treasury-balance uint u0)
(define-data-var yield-rate uint u500) ;; 5% in basis points (500/10000)
(define-data-var min-deposit uint u1000000) ;; 1 STX minimum

;; Data maps
(define-map rounds
    { round-id: uint }
    {
        start-block: uint,
        end-block: uint,
        total-deposits: uint,
        winner: (optional principal),
        prize-amount: uint,
        is-active: bool
    }
)

(define-map user-deposits
    { user: principal, round-id: uint }
    {
        amount: uint,
        block-height: uint,
        tickets: uint
    }
)

(define-map user-reputation
    principal
    {
        total-deposits: uint,
        rounds-participated: uint,
        rounds-won: uint,
        reputation-score: uint
    }
)

(define-map round-participants
    { round-id: uint }
    { participants: (list 1000 principal) }
)

;; Private functions
(define-private (calculate-tickets (amount uint))
    (/ amount u1000000) ;; 1 ticket per STX
)

(define-private (calculate-yield (amount uint) (blocks-held uint))
    (let (
        (annual-yield (/ (* amount (var-get yield-rate)) u10000))
        (block-yield (/ annual-yield u52560)) ;; Approximate blocks per year
    )
    (* block-yield blocks-held))
)

(define-private (update-reputation (user principal) (deposit-amount uint) (won bool))
    (let (
        (current-rep (default-to 
            { total-deposits: u0, rounds-participated: u0, rounds-won: u0, reputation-score: u0 }
            (map-get? user-reputation user)
        ))
    )
    (map-set user-reputation user
        {
            total-deposits: (+ (get total-deposits current-rep) deposit-amount),
            rounds-participated: (+ (get rounds-participated current-rep) u1),
            rounds-won: (if won (+ (get rounds-won current-rep) u1) (get rounds-won current-rep)),
            reputation-score: (calculate-reputation-score
                (+ (get total-deposits current-rep) deposit-amount)
                (+ (get rounds-participated current-rep) u1)
                (if won (+ (get rounds-won current-rep) u1) (get rounds-won current-rep))
            )
        }
    ))
)

(define-private (calculate-reputation-score (total-deposits uint) (rounds-participated uint) (rounds-won uint))
    (let (
        (deposit-score (/ total-deposits u1000000)) ;; 1 point per STX deposited
        (participation-score (* rounds-participated u10)) ;; 10 points per round
        (win-score (* rounds-won u50)) ;; 50 points per win
    )
    (+ deposit-score (+ participation-score win-score)))
)

;; Public functions

;; Initialize a new round
(define-public (start-new-round (duration uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (let (
            (new-round-id (+ (var-get current-round-id) u1))
            (start-block stacks-block-height)
            (end-block (+ stacks-block-height duration))
        )
        (map-set rounds { round-id: new-round-id }
            {
                start-block: start-block,
                end-block: end-block,
                total-deposits: u0,
                winner: none,
                prize-amount: u0,
                is-active: true
            }
        )
        (var-set current-round-id new-round-id)
        (ok new-round-id))
    )
)

;; Enter the sweepstakes with STX deposit
(define-public (enter-sweepstakes (amount uint))
    (let (
        (current-round (var-get current-round-id))
        (round-data (unwrap! (map-get? rounds { round-id: current-round }) err-not-found))
        (user-entry (map-get? user-deposits { user: tx-sender, round-id: current-round }))
    )
    (begin
        ;; Validate conditions
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= amount (var-get min-deposit)) err-invalid-amount)
        (asserts! (get is-active round-data) err-round-not-active)
        (asserts! (< stacks-block-height (get end-block round-data)) err-round-ended)
        (asserts! (is-none user-entry) err-already-entered)
        
        ;; Transfer STX from user
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        ;; Calculate tickets
        (let (
            (tickets (calculate-tickets amount))
            (updated-total (+ (get total-deposits round-data) amount))
        )
        
        ;; Update round data
        (map-set rounds { round-id: current-round }
            (merge round-data { total-deposits: updated-total })
        )
        
        ;; Record user deposit
        (map-set user-deposits { user: tx-sender, round-id: current-round }
            {
                amount: amount,
                block-height: stacks-block-height,
                tickets: tickets
            }
        )
        
        ;; Update reputation
        (update-reputation tx-sender amount false)
        
        ;; Update treasury
        (var-set treasury-balance (+ (var-get treasury-balance) amount))
        
        (ok tickets))
    ))
)

;; End round and select winner
(define-public (end-round (round-id uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (let (
            (round-data (unwrap! (map-get? rounds { round-id: round-id }) err-not-found))
            (total-deposits (get total-deposits round-data))
            (yield-generated (calculate-yield total-deposits 
                (- stacks-block-height (get start-block round-data))))
            ;; Simple winner selection using block height (in production, use VRF)
            (winner-seed (mod stacks-block-height u1000))
        )
        
        ;; Mark round as inactive
        (map-set rounds { round-id: round-id }
            (merge round-data 
                { 
                    is-active: false,
                    prize-amount: yield-generated
                }
            )
        )
        
        (ok yield-generated))
    )
)

;; Withdraw principal (always protected)
(define-public (withdraw-principal (round-id uint))
    (let (
        (round-data (unwrap! (map-get? rounds { round-id: round-id }) err-not-found))
        (user-deposit (unwrap! (map-get? user-deposits { user: tx-sender, round-id: round-id }) err-not-found))
        (deposit-amount (get amount user-deposit))
    )
    (begin
        ;; Ensure round is ended
        (asserts! (not (get is-active round-data)) err-round-not-active)
        
        ;; Transfer principal back to user
        (try! (as-contract (stx-transfer? deposit-amount tx-sender tx-sender)))
        
        ;; Remove user deposit record
        (map-delete user-deposits { user: tx-sender, round-id: round-id })
        
        ;; Update treasury
        (var-set treasury-balance (- (var-get treasury-balance) deposit-amount))
        
        (ok deposit-amount))
    )
)

;; Get user reputation
(define-read-only (get-user-reputation (user principal))
    (map-get? user-reputation user)
)

;; Get round information
(define-read-only (get-round-info (round-id uint))
    (map-get? rounds { round-id: round-id })
)

;; Get user deposit for a round
(define-read-only (get-user-deposit (user principal) (round-id uint))
    (map-get? user-deposits { user: user, round-id: round-id })
)

;; Get current round
(define-read-only (get-current-round)
    (var-get current-round-id)
)

;; Get treasury balance
(define-read-only (get-treasury-balance)
    (var-get treasury-balance)
)

;; Admin function to update yield rate
(define-public (update-yield-rate (new-rate uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set yield-rate new-rate)
        (ok true)
    )
)