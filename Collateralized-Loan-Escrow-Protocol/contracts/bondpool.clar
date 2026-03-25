;; BondPool: Collateralized Peer-to-Peer Loan Escrow
;; STX-denominated, no oracle required

(define-constant ERR-NOT-BORROWER (err u400))
(define-constant ERR-NOT-LENDER (err u401))
(define-constant ERR-BAD-REQUEST (err u402))
(define-constant ERR-WRONG-STATE (err u403))
(define-constant ERR-TRANSFER-FAIL (err u404))
(define-constant ERR-DEADLINE-ACTIVE (err u405))
(define-constant ERR-DEADLINE-PASSED (err u406))
(define-constant ERR-BAD-PARAMS (err u407))

;; Request states
(define-constant ST-OPEN u0)
(define-constant ST-FUNDED u1)
(define-constant ST-REPAID u2)
(define-constant ST-LIQUIDATED u3)
(define-constant ST-CANCELLED u4)

(define-map loan-requests
    uint
    {
        borrower: principal,
        lender: (optional principal),
        collateral: uint,        ;; STX locked by borrower
        principal: uint,         ;; STX lender sends
        repayment: uint,         ;; principal + interest
        deadline: uint,          ;; block-height deadline
        status: uint
    }
)

(define-data-var request-nonce uint u0)


(define-read-only (get-request (rid uint))
    (map-get? loan-requests rid)
)

(define-read-only (is-open (rid uint))
    (match (map-get? loan-requests rid)
        r (is-eq (get status r) ST-OPEN)
        false
    )
)

(define-read-only (is-defaulted (rid uint))
    (match (map-get? loan-requests rid)
        r (and
            (is-eq (get status r) ST-FUNDED)
            (> block-height (get deadline r)))
        false
    )
)

;; Borrower posts collateral and defines terms
(define-public (request-loan
    (collateral uint)
    (principal uint)
    (interest uint)
    (deadline-blocks uint))
    (begin
        (asserts! (> collateral u0) ERR-BAD-PARAMS)
        (asserts! (> principal u0) ERR-BAD-PARAMS)
        (asserts! (> deadline-blocks u0) ERR-BAD-PARAMS)
        (let (
            (rid (+ (var-get request-nonce) u1))
            (repayment (+ principal interest))
        )
            (try! (stx-transfer? collateral tx-sender (as-contract tx-sender)))
            (map-set loan-requests rid
                {
                    borrower: tx-sender,
                    lender: none,
                    collateral: collateral,
                    principal: principal,
                    repayment: repayment,
                    deadline: (+ block-height deadline-blocks),
                    status: ST-OPEN
                }
            )
            (var-set request-nonce rid)
            (ok rid)
        )
    )
)

;; Lender funds an open request
(define-public (fund-loan (rid uint))
    (let ((req (unwrap! (map-get? loan-requests rid) ERR-BAD-REQUEST)))
        (asserts! (is-eq (get status req) ST-OPEN) ERR-WRONG-STATE)
        (asserts! (<= block-height (get deadline req)) ERR-DEADLINE-PASSED)
        (try! (stx-transfer? (get principal req) tx-sender (as-contract tx-sender)))
        ;; Release principal to borrower
        (try! (as-contract
            (stx-transfer? (get principal req) tx-sender (get borrower req))))
        (map-set loan-requests rid
            (merge req { lender: (some tx-sender), status: ST-FUNDED })
        )
        (ok true)
    )
)

;; Borrower repays; collateral + overage returned, lender gets repayment
(define-public (repay (rid uint))
    (let ((req (unwrap! (map-get? loan-requests rid) ERR-BAD-REQUEST)))
        (asserts! (is-eq tx-sender (get borrower req)) ERR-NOT-BORROWER)
        (asserts! (is-eq (get status req) ST-FUNDED) ERR-WRONG-STATE)
        (asserts! (<= block-height (get deadline req)) ERR-DEADLINE-PASSED)
        (let ((lender-addr (unwrap! (get lender req) ERR-NOT-LENDER)))
            ;; Borrower sends repayment to contract
            (try! (stx-transfer? (get repayment req) tx-sender (as-contract tx-sender)))
            ;; Lender receives repayment
            (try! (as-contract
                (stx-transfer? (get repayment req) tx-sender lender-addr)))
            ;; Borrower gets collateral back
            (try! (as-contract
                (stx-transfer? (get collateral req) tx-sender (get borrower req))))
            (map-set loan-requests rid (merge req { status: ST-REPAID }))
            (ok true)
        )
    )
)

;; Lender (or anyone) liquidates after deadline
(define-public (liquidate (rid uint))
    (let ((req (unwrap! (map-get? loan-requests rid) ERR-BAD-REQUEST)))
        (asserts! (is-eq (get status req) ST-FUNDED) ERR-WRONG-STATE)
        (asserts! (> block-height (get deadline req)) ERR-DEADLINE-ACTIVE)
        (let ((lender-addr (unwrap! (get lender req) ERR-NOT-LENDER)))
            ;; Lender claims collateral
            (try! (as-contract
                (stx-transfer? (get collateral req) tx-sender lender-addr)))
            (map-set loan-requests rid (merge req { status: ST-LIQUIDATED }))
            (ok true)
        )
    )
)

;; Borrower cancels before funding
(define-public (cancel-request (rid uint))
    (let ((req (unwrap! (map-get? loan-requests rid) ERR-BAD-REQUEST)))
        (asserts! (is-eq tx-sender (get borrower req)) ERR-NOT-BORROWER)
        (asserts! (is-eq (get status req) ST-OPEN) ERR-WRONG-STATE)
        ;; Return collateral
        (try! (as-contract
            (stx-transfer? (get collateral req) tx-sender (get borrower req))))
        (map-set loan-requests rid (merge req { status: ST-CANCELLED }))
        (ok true)
    )
)