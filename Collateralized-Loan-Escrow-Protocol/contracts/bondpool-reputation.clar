;; BondPool Reputation Contract

(define-map reputations
    principal
    {
        repaid: uint,
        defaulted: uint
    }
)

(define-read-only (get-rep (user principal))
    (default-to { repaid: u0, defaulted: u0 }
        (map-get? reputations user))
)

(define-public (record-repayment (user principal))
    (let ((data (get-rep user)))
        (map-set reputations user
            {
                repaid: (+ (get repaid data) u1),
                defaulted: (get defaulted data)
            }
        )
        (ok true)
    )
)

(define-public (record-default (user principal))
    (let ((data (get-rep user)))
        (map-set reputations user
            {
                repaid: (get repaid data),
                defaulted: (+ (get defaulted data) u1)
            }
        )
        (ok true)
    )
)