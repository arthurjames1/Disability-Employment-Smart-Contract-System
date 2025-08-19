;; Accommodation Request Contract
;; Manages reasonable accommodation requests and implementation tracking

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-REQUEST-NOT-FOUND (err u201))
(define-constant ERR-INVALID-STATUS (err u202))
(define-constant ERR-INVALID-PRIORITY (err u203))
(define-constant ERR-INVALID-RATING (err u204))
(define-constant ERR-ALREADY-REVIEWED (err u205))
(define-constant ERR-INVALID-COST (err u206))

;; Data Variables
(define-data-var next-request-id uint u1)
(define-data-var total-requests uint u0)
(define-data-var approved-requests uint u0)
(define-data-var implemented-requests uint u0)

;; Request Status Types
(define-constant STATUS-SUBMITTED u1)
(define-constant STATUS-UNDER-REVIEW u2)
(define-constant STATUS-APPROVED u3)
(define-constant STATUS-DENIED u4)
(define-constant STATUS-IMPLEMENTED u5)
(define-constant STATUS-CANCELLED u6)

;; Priority Levels
(define-constant PRIORITY-LOW u1)
(define-constant PRIORITY-MEDIUM u2)
(define-constant PRIORITY-HIGH u3)
(define-constant PRIORITY-URGENT u4)

;; Accommodation Categories
(define-constant CATEGORY-PHYSICAL u1)
(define-constant CATEGORY-COGNITIVE u2)
(define-constant CATEGORY-SENSORY u3)
(define-constant CATEGORY-TECHNOLOGY u4)
(define-constant CATEGORY-SCHEDULE u5)
(define-constant CATEGORY-POLICY u6)

;; Data Maps
(define-map accommodation-requests
  { request-id: uint }
  {
    requester: principal,
    employer: principal,
    disability-type: (string-ascii 100),
    accommodation-type: (string-ascii 200),
    category: uint,
    description: (string-ascii 500),
    justification: (string-ascii 400),
    priority: uint,
    estimated-cost: uint,
    status: uint,
    submitted-at: uint,
    reviewed-at: (optional uint),
    implemented-at: (optional uint),
    reviewer: (optional principal)
  }
)

(define-map accommodation-reviews
  { request-id: uint }
  {
    reviewer: principal,
    decision: uint,
    review-notes: (string-ascii 400),
    alternative-suggestion: (optional (string-ascii 300)),
    approved-cost: (optional uint),
    implementation-timeline: (optional uint),
    reviewed-at: uint
  }
)

(define-map accommodation-implementations
  { request-id: uint }
  {
    implementer: principal,
    actual-cost: uint,
    implementation-notes: (string-ascii 400),
    completion-date: uint,
    effectiveness-rating: (optional uint),
    employee-satisfaction: (optional uint),
    follow-up-needed: bool
  }
)

(define-map employer-accommodation-stats
  { employer: principal }
  {
    total-requests-received: uint,
    total-approved: uint,
    total-implemented: uint,
    avg-implementation-time: uint,
    total-cost-invested: uint,
    avg-effectiveness-rating: uint
  }
)

(define-map requester-history
  { requester: principal }
  {
    total-requests: uint,
    approved-requests: uint,
    implemented-requests: uint,
    avg-satisfaction: uint
  }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-request-employer (request-id uint))
  (match (map-get? accommodation-requests { request-id: request-id })
    request-data (is-eq tx-sender (get employer request-data))
    false
  )
)

(define-private (is-request-requester (request-id uint))
  (match (map-get? accommodation-requests { request-id: request-id })
    request-data (is-eq tx-sender (get requester request-data))
    false
  )
)

;; Request Management Functions
(define-public (submit-accommodation-request
  (employer principal)
  (disability-type (string-ascii 100))
  (accommodation-type (string-ascii 200))
  (category uint)
  (description (string-ascii 500))
  (justification (string-ascii 400))
  (priority uint)
  (estimated-cost uint)
)
  (let
    (
      (request-id (var-get next-request-id))
    )
    (asserts! (and (>= category CATEGORY-PHYSICAL) (<= category CATEGORY-POLICY)) ERR-INVALID-STATUS)
    (asserts! (and (>= priority PRIORITY-LOW) (<= priority PRIORITY-URGENT)) ERR-INVALID-PRIORITY)

    (map-set accommodation-requests
      { request-id: request-id }
      {
        requester: tx-sender,
        employer: employer,
        disability-type: disability-type,
        accommodation-type: accommodation-type,
        category: category,
        description: description,
        justification: justification,
        priority: priority,
        estimated-cost: estimated-cost,
        status: STATUS-SUBMITTED,
        submitted-at: block-height,
        reviewed-at: none,
        implemented-at: none,
        reviewer: none
      }
    )

    ;; Update stats
    (var-set next-request-id (+ request-id u1))
    (var-set total-requests (+ (var-get total-requests) u1))

    ;; Update requester history
    (map-set requester-history
      { requester: tx-sender }
      (merge
        (default-to
          { total-requests: u0, approved-requests: u0, implemented-requests: u0, avg-satisfaction: u0 }
          (map-get? requester-history { requester: tx-sender })
        )
        { total-requests: (+ (get total-requests
          (default-to { total-requests: u0, approved-requests: u0, implemented-requests: u0, avg-satisfaction: u0 }
            (map-get? requester-history { requester: tx-sender }))) u1) }
      )
    )

    ;; Update employer stats
    (map-set employer-accommodation-stats
      { employer: employer }
      (merge
        (default-to
          { total-requests-received: u0, total-approved: u0, total-implemented: u0,
            avg-implementation-time: u0, total-cost-invested: u0, avg-effectiveness-rating: u0 }
          (map-get? employer-accommodation-stats { employer: employer })
        )
        { total-requests-received: (+ (get total-requests-received
          (default-to { total-requests-received: u0, total-approved: u0, total-implemented: u0,
            avg-implementation-time: u0, total-cost-invested: u0, avg-effectiveness-rating: u0 }
            (map-get? employer-accommodation-stats { employer: employer }))) u1) }
      )
    )

    (ok request-id)
  )
)

(define-public (update-request-status (request-id uint) (new-status uint))
  (let
    (
      (request-data (unwrap! (map-get? accommodation-requests { request-id: request-id }) ERR-REQUEST-NOT-FOUND))
    )
    (asserts! (is-request-employer request-id) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= new-status STATUS-SUBMITTED) (<= new-status STATUS-CANCELLED)) ERR-INVALID-STATUS)

    (map-set accommodation-requests
      { request-id: request-id }
      (merge request-data { status: new-status })
    )
    (ok true)
  )
)

;; Review Functions
(define-public (review-accommodation-request
  (request-id uint)
  (decision uint)
  (review-notes (string-ascii 400))
  (alternative-suggestion (optional (string-ascii 300)))
  (approved-cost (optional uint))
  (implementation-timeline (optional uint))
)
  (let
    (
      (request-data (unwrap! (map-get? accommodation-requests { request-id: request-id }) ERR-REQUEST-NOT-FOUND))
    )
    (asserts! (is-request-employer request-id) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status request-data) STATUS-SUBMITTED) ERR-ALREADY-REVIEWED)
    (asserts! (or (is-eq decision STATUS-APPROVED) (is-eq decision STATUS-DENIED)) ERR-INVALID-STATUS)

    ;; Update request status
    (map-set accommodation-requests
      { request-id: request-id }
      (merge request-data
        {
          status: decision,
          reviewed-at: (some block-height),
          reviewer: (some tx-sender)
        }
      )
    )

    ;; Record review details
    (map-set accommodation-reviews
      { request-id: request-id }
      {
        reviewer: tx-sender,
        decision: decision,
        review-notes: review-notes,
        alternative-suggestion: alternative-suggestion,
        approved-cost: approved-cost,
        implementation-timeline: implementation-timeline,
        reviewed-at: block-height
      }
    )

    ;; Update stats if approved
    (if (is-eq decision STATUS-APPROVED)
      (begin
        (var-set approved-requests (+ (var-get approved-requests) u1))
        ;; Update employer stats
        (map-set employer-accommodation-stats
          { employer: (get employer request-data) }
          (merge
            (default-to
              { total-requests-received: u0, total-approved: u0, total-implemented: u0,
                avg-implementation-time: u0, total-cost-invested: u0, avg-effectiveness-rating: u0 }
              (map-get? employer-accommodation-stats { employer: (get employer request-data) })
            )
            { total-approved: (+ (get total-approved
              (default-to { total-requests-received: u0, total-approved: u0, total-implemented: u0,
                avg-implementation-time: u0, total-cost-invested: u0, avg-effectiveness-rating: u0 }
                (map-get? employer-accommodation-stats { employer: (get employer request-data) }))) u1) }
          )
        )
        ;; Update requester history
        (map-set requester-history
          { requester: (get requester request-data) }
          (merge
            (default-to
              { total-requests: u0, approved-requests: u0, implemented-requests: u0, avg-satisfaction: u0 }
              (map-get? requester-history { requester: (get requester request-data) })
            )
            { approved-requests: (+ (get approved-requests
              (default-to { total-requests: u0, approved-requests: u0, implemented-requests: u0, avg-satisfaction: u0 }
                (map-get? requester-history { requester: (get requester request-data) }))) u1) }
          )
        )
      )
      true
    )

    (ok true)
  )
)

;; Implementation Functions
(define-public (record-implementation
  (request-id uint)
  (actual-cost uint)
  (implementation-notes (string-ascii 400))
  (follow-up-needed bool)
)
  (let
    (
      (request-data (unwrap! (map-get? accommodation-requests { request-id: request-id }) ERR-REQUEST-NOT-FOUND))
    )
    (asserts! (is-request-employer request-id) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status request-data) STATUS-APPROVED) ERR-INVALID-STATUS)
    (asserts! (> actual-cost u0) ERR-INVALID-COST)

    ;; Update request status
    (map-set accommodation-requests
      { request-id: request-id }
      (merge request-data
        {
          status: STATUS-IMPLEMENTED,
          implemented-at: (some block-height)
        }
      )
    )

    ;; Record implementation details
    (map-set accommodation-implementations
      { request-id: request-id }
      {
        implementer: tx-sender,
        actual-cost: actual-cost,
        implementation-notes: implementation-notes,
        completion-date: block-height,
        effectiveness-rating: none,
        employee-satisfaction: none,
        follow-up-needed: follow-up-needed
      }
    )

    ;; Update stats
    (var-set implemented-requests (+ (var-get implemented-requests) u1))

    ;; Update employer stats
    (map-set employer-accommodation-stats
      { employer: (get employer request-data) }
      (merge
        (default-to
          { total-requests-received: u0, total-approved: u0, total-implemented: u0,
            avg-implementation-time: u0, total-cost-invested: u0, avg-effectiveness-rating: u0 }
          (map-get? employer-accommodation-stats { employer: (get employer request-data) })
        )
        {
          total-implemented: (+ (get total-implemented
            (default-to { total-requests-received: u0, total-approved: u0, total-implemented: u0,
              avg-implementation-time: u0, total-cost-invested: u0, avg-effectiveness-rating: u0 }
              (map-get? employer-accommodation-stats { employer: (get employer request-data) }))) u1),
          total-cost-invested: (+ (get total-cost-invested
            (default-to { total-requests-received: u0, total-approved: u0, total-implemented: u0,
              avg-implementation-time: u0, total-cost-invested: u0, avg-effectiveness-rating: u0 }
              (map-get? employer-accommodation-stats { employer: (get employer request-data) }))) actual-cost)
        }
      )
    )

    ;; Update requester history
    (map-set requester-history
      { requester: (get requester request-data) }
      (merge
        (default-to
          { total-requests: u0, approved-requests: u0, implemented-requests: u0, avg-satisfaction: u0 }
          (map-get? requester-history { requester: (get requester request-data) })
        )
        { implemented-requests: (+ (get implemented-requests
          (default-to { total-requests: u0, approved-requests: u0, implemented-requests: u0, avg-satisfaction: u0 }
            (map-get? requester-history { requester: (get requester request-data) }))) u1) }
      )
    )

    (ok true)
  )
)

;; Feedback Functions
(define-public (rate-accommodation-effectiveness (request-id uint) (effectiveness-rating uint) (employee-satisfaction uint))
  (let
    (
      (request-data (unwrap! (map-get? accommodation-requests { request-id: request-id }) ERR-REQUEST-NOT-FOUND))
      (impl-data (unwrap! (map-get? accommodation-implementations { request-id: request-id }) ERR-REQUEST-NOT-FOUND))
    )
    (asserts! (is-request-requester request-id) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= effectiveness-rating u1) (<= effectiveness-rating u5)) ERR-INVALID-RATING)
    (asserts! (and (>= employee-satisfaction u1) (<= employee-satisfaction u5)) ERR-INVALID-RATING)

    (map-set accommodation-implementations
      { request-id: request-id }
      (merge impl-data
        {
          effectiveness-rating: (some effectiveness-rating),
          employee-satisfaction: (some employee-satisfaction)
        }
      )
    )
    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-accommodation-request (request-id uint))
  (map-get? accommodation-requests { request-id: request-id })
)

(define-read-only (get-accommodation-review (request-id uint))
  (map-get? accommodation-reviews { request-id: request-id })
)

(define-read-only (get-accommodation-implementation (request-id uint))
  (map-get? accommodation-implementations { request-id: request-id })
)

(define-read-only (get-employer-accommodation-stats (employer principal))
  (map-get? employer-accommodation-stats { employer: employer })
)

(define-read-only (get-requester-history (requester principal))
  (map-get? requester-history { requester: requester })
)

(define-read-only (get-system-accommodation-stats)
  {
    total-requests: (var-get total-requests),
    approved-requests: (var-get approved-requests),
    implemented-requests: (var-get implemented-requests),
    approval-rate: (if (> (var-get total-requests) u0)
                     (/ (* (var-get approved-requests) u100) (var-get total-requests))
                     u0),
    implementation-rate: (if (> (var-get approved-requests) u0)
                           (/ (* (var-get implemented-requests) u100) (var-get approved-requests))
                           u0)
  }
)
