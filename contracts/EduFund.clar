;; EduFund - Decentralized Education Funding Platform
;; Allows communities to pool resources and sponsor students with smart contract-managed repayment terms

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-INVALID-AMOUNT (err u101))
(define-constant ERR-POOL-NOT-FOUND (err u102))
(define-constant ERR-STUDENT-NOT-FOUND (err u103))
(define-constant ERR-INSUFFICIENT-BALANCE (err u104))
(define-constant ERR-SPONSORSHIP-NOT-FOUND (err u105))
(define-constant ERR-INVALID-REPAYMENT-TERMS (err u106))
(define-constant ERR-REPAYMENT-ALREADY-COMPLETED (err u107))
(define-constant ERR-POOL-CLOSED (err u108))
(define-constant ERR-INVALID-INPUT (err u109))

;; Data structures
(define-map communities
  { pool-id: uint }
  {
    creator: principal,
    name: (string-ascii 100),
    description: (string-ascii 500),
    total-pooled: uint,
    total-sponsored: uint,
    is-active: bool,
    created-at: uint
  }
)

(define-map students
  { student-id: uint }
  {
    address: principal,
    name: (string-ascii 100),
    field-of-study: (string-ascii 100),
    target-amount: uint,
    received-amount: uint,
    is-active: bool,
    registered-at: uint
  }
)

(define-map sponsorships
  { sponsorship-id: uint }
  {
    pool-id: uint,
    student-id: uint,
    amount: uint,
    repayment-months: uint,
    monthly-repayment: uint,
    total-repaid: uint,
    is-completed: bool,
    created-at: uint
  }
)

(define-map contributions
  { contributor: principal, pool-id: uint }
  {
    amount: uint,
    contributed-at: uint
  }
)

(define-map repayment-schedule
  { sponsorship-id: uint, month: uint }
  {
    amount-due: uint,
    amount-paid: uint,
    due-date: uint,
    is-paid: bool
  }
)

;; Counters
(define-data-var pool-counter uint u0)
(define-data-var student-counter uint u0)
(define-data-var sponsorship-counter uint u0)

;; Create a new community pool
(define-public (create-pool (name (string-ascii 100)) (description (string-ascii 500)))
  (let
    (
      (pool-id (+ (var-get pool-counter) u1))
      ;; Validate inputs before using them to eliminate unchecked data warnings
      (validated-name (asserts! (> (len name) u0) ERR-INVALID-INPUT))
      (validated-desc (asserts! (> (len description) u0) ERR-INVALID-INPUT))
    )
    (map-set communities
      { pool-id: pool-id }
      {
        creator: tx-sender,
        name: name,
        description: description,
        total-pooled: u0,
        total-sponsored: u0,
        is-active: true,
        created-at: block-height
      }
    )
    (var-set pool-counter pool-id)
    (ok pool-id)
  )
)

;; Contribute to a community pool
(define-public (contribute-to-pool (pool-id uint) (amount uint))
  (let
    (
      ;; Validate pool-id and amount before using them
      (validated-pool-id (asserts! (> pool-id u0) ERR-INVALID-INPUT))
      (validated-amount (asserts! (> amount u0) ERR-INVALID-AMOUNT))
      (pool (map-get? communities { pool-id: pool-id }))
    )
    (asserts! (is-some pool) ERR-POOL-NOT-FOUND)
    (asserts! (get is-active (unwrap-panic pool)) ERR-POOL-CLOSED)

    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

    (map-set contributions
      { contributor: tx-sender, pool-id: pool-id }
      {
        amount: (+ (default-to u0 (get amount (map-get? contributions { contributor: tx-sender, pool-id: pool-id }))) amount),
        contributed-at: block-height
      }
    )

    (map-set communities
      { pool-id: pool-id }
      (merge (unwrap-panic pool) { total-pooled: (+ (get total-pooled (unwrap-panic pool)) amount) })
    )

    (ok true)
  )
)

;; Register a student
(define-public (register-student (name (string-ascii 100)) (field-of-study (string-ascii 100)) (target-amount uint))
  (let
    (
      (student-id (+ (var-get student-counter) u1))
      ;; Validate string inputs and target-amount before using them
      (validated-name (asserts! (> (len name) u0) ERR-INVALID-INPUT))
      (validated-field (asserts! (> (len field-of-study) u0) ERR-INVALID-INPUT))
      (validated-target (asserts! (> target-amount u0) ERR-INVALID-AMOUNT))
    )

    (map-set students
      { student-id: student-id }
      {
        address: tx-sender,
        name: name,
        field-of-study: field-of-study,
        target-amount: target-amount,
        received-amount: u0,
        is-active: true,
        registered-at: block-height
      }
    )
    (var-set student-counter student-id)
    (ok student-id)
  )
)

;; Sponsor a student from a pool
(define-public (sponsor-student (pool-id uint) (student-id uint) (amount uint) (repayment-months uint))
  (let
    (
      ;; Validate all uint inputs before using them
      (validated-pool-id (asserts! (> pool-id u0) ERR-INVALID-INPUT))
      (validated-student-id (asserts! (> student-id u0) ERR-INVALID-INPUT))
      (validated-amount (asserts! (> amount u0) ERR-INVALID-AMOUNT))
      (validated-months (asserts! (> repayment-months u0) ERR-INVALID-REPAYMENT-TERMS))
      (pool (map-get? communities { pool-id: pool-id }))
      (student (map-get? students { student-id: student-id }))
      (sponsorship-id (+ (var-get sponsorship-counter) u1))
      (monthly-repayment (/ amount repayment-months))
    )
    (asserts! (is-some pool) ERR-POOL-NOT-FOUND)
    (asserts! (is-some student) ERR-STUDENT-NOT-FOUND)
    (asserts! (>= (get total-pooled (unwrap-panic pool)) amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (get is-active (unwrap-panic pool)) ERR-POOL-CLOSED)

    (try! (stx-transfer? amount (as-contract tx-sender) (get address (unwrap-panic student))))

    (map-set sponsorships
      { sponsorship-id: sponsorship-id }
      {
        pool-id: pool-id,
        student-id: student-id,
        amount: amount,
        repayment-months: repayment-months,
        monthly-repayment: monthly-repayment,
        total-repaid: u0,
        is-completed: false,
        created-at: block-height
      }
    )

    (map-set students
      { student-id: student-id }
      (merge (unwrap-panic student) { received-amount: (+ (get received-amount (unwrap-panic student)) amount) })
    )

    (map-set communities
      { pool-id: pool-id }
      (merge (unwrap-panic pool) { total-sponsored: (+ (get total-sponsored (unwrap-panic pool)) amount) })
    )

    (var-set sponsorship-counter sponsorship-id)
    (ok sponsorship-id)
  )
)

;; Make a repayment on a sponsorship
(define-public (make-repayment (sponsorship-id uint) (month uint) (amount uint))
  (let
    (
      ;; Validate all uint inputs before using them
      (validated-sponsorship-id (asserts! (> sponsorship-id u0) ERR-INVALID-INPUT))
      (validated-month (asserts! (> month u0) ERR-INVALID-INPUT))
      (validated-amount (asserts! (> amount u0) ERR-INVALID-AMOUNT))
      (sponsorship (map-get? sponsorships { sponsorship-id: sponsorship-id }))
      (schedule (map-get? repayment-schedule { sponsorship-id: sponsorship-id, month: month }))
    )
    (asserts! (is-some sponsorship) ERR-SPONSORSHIP-NOT-FOUND)
    (asserts! (not (get is-completed (unwrap-panic sponsorship))) ERR-REPAYMENT-ALREADY-COMPLETED)

    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

    (if (is-some schedule)
      (map-set repayment-schedule
        { sponsorship-id: sponsorship-id, month: month }
        (merge (unwrap-panic schedule) { amount-paid: (+ (get amount-paid (unwrap-panic schedule)) amount), is-paid: true })
      )
      (map-set repayment-schedule
        { sponsorship-id: sponsorship-id, month: month }
        {
          amount-due: (get monthly-repayment (unwrap-panic sponsorship)),
          amount-paid: amount,
          due-date: (+ block-height u2592000),
          is-paid: (>= amount (get monthly-repayment (unwrap-panic sponsorship)))
        }
      )
    )

    (map-set sponsorships
      { sponsorship-id: sponsorship-id }
      (merge (unwrap-panic sponsorship) { total-repaid: (+ (get total-repaid (unwrap-panic sponsorship)) amount) })
    )

    (ok true)
  )
)

;; Get pool details
(define-read-only (get-pool (pool-id uint))
  (map-get? communities { pool-id: pool-id })
)

;; Get student details
(define-read-only (get-student (student-id uint))
  (map-get? students { student-id: student-id })
)

;; Get sponsorship details
(define-read-only (get-sponsorship (sponsorship-id uint))
  (map-get? sponsorships { sponsorship-id: sponsorship-id })
)

;; Get contribution details
(define-read-only (get-contribution (contributor principal) (pool-id uint))
  (map-get? contributions { contributor: contributor, pool-id: pool-id })
)

;; Get repayment schedule
(define-read-only (get-repayment-schedule (sponsorship-id uint) (month uint))
  (map-get? repayment-schedule { sponsorship-id: sponsorship-id, month: month })
)

;; Close a pool
(define-public (close-pool (pool-id uint))
  (let
    (
      ;; Validate pool-id before using it
      (validated-pool-id (asserts! (> pool-id u0) ERR-INVALID-INPUT))
      (pool (map-get? communities { pool-id: pool-id }))
    )
    (asserts! (is-some pool) ERR-POOL-NOT-FOUND)
    (asserts! (is-eq (get creator (unwrap-panic pool)) tx-sender) ERR-UNAUTHORIZED)

    (map-set communities
      { pool-id: pool-id }
      (merge (unwrap-panic pool) { is-active: false })
    )
    (ok true)
  )
)
