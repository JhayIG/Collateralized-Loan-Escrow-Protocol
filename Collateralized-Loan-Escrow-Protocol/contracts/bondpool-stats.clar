;; BondPool Stats Contract

(define-data-var total-loans uint u0)
(define-data-var total-volume uint u0)
(define-data-var total-liquidations uint u0)

(define-public (record-loan (amount uint))
    (begin
        (var-set total-loans (+ (var-get total-loans) u1))
        (var-set total-volume (+ (var-get total-volume) amount))
        (ok true)
    )
)

(define-public (record-liquidation)
    (begin
        (var-set total-liquidations (+ (var-get total-liquidations) u1))
        (ok true)
    )
)

(define-read-only (get-stats)
    {
        total-loans: (var-get total-loans),
        total-volume: (var-get total-volume),
        total-liquidations: (var-get total-liquidations)
    }
)