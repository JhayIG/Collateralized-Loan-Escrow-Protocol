;; BondPool Config Contract

(define-data-var admin principal tx-sender)
(define-data-var protocol-fee-bps uint u50) ;; 0.5%
(define-data-var min-collateral uint u1000)
(define-data-var max-duration uint u1440) ;; ~10 days (assuming 10 min blocks)

(define-constant ERR-NOT-AUTH (err u500))

(define-read-only (get-config)
    {
        admin: (var-get admin),
        fee-bps: (var-get protocol-fee-bps),
        min-collateral: (var-get min-collateral),
        max-duration: (var-get max-duration)
    }
)

(define-public (set-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTH)
        (var-set protocol-fee-bps new-fee)
        (ok true)
    )
)

(define-public (set-limits (min uint) (max uint))
    (begin
        (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTH)
        (var-set min-collateral min)
        (var-set max-duration max)
        (ok true)
    )
)