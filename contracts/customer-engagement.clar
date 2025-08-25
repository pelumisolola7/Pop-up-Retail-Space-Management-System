;; Customer Engagement Contract
;; Manages customer feedback, reviews, and engagement tracking

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-FEEDBACK-NOT-FOUND (err u501))
(define-constant ERR-INVALID-RATING (err u502))
(define-constant ERR-CUSTOMER-NOT-FOUND (err u503))
(define-constant ERR-REWARD-NOT-FOUND (err u504))
(define-constant ERR-INSUFFICIENT-POINTS (err u505))

;; Data Variables
(define-data-var feedback-counter uint u0)
(define-data-var customer-counter uint u0)
(define-data-var reward-counter uint u0)

;; Data Maps
(define-map customer-profiles
  { customer-id: uint }
  {
    wallet: principal,
    email: (optional (string-ascii 100)),
    name: (optional (string-ascii 100)),
    total-visits: uint,
    total-spent: uint,
    loyalty-points: uint,
    preferred-categories: (list 5 (string-ascii 50)),
    registration-date: uint,
    last-visit: uint
  }
)

(define-map customer-feedback
  { feedback-id: uint }
  {
    customer-id: uint,
    event-id: uint,
    vendor-id: (optional uint),
    venue-id: uint,
    overall-rating: uint,
    venue-rating: uint,
    vendor-rating: (optional uint),
    comments: (string-ascii 1000),
    categories: (list 5 (string-ascii 50)),
    would-recommend: bool,
    submitted-at: uint,
    is-verified: bool
  }
)

(define-map event-reviews
  { event-id: uint, customer-id: uint }
  {
    attendance-confirmed: bool,
    check-in-time: (optional uint),
    check-out-time: (optional uint),
    products-purchased: (list 10 (string-ascii 100)),
    total-spent: uint,
    favorite-vendor: (optional uint)
  }
)

(define-map loyalty-rewards
  { reward-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    points-required: uint,
    reward-type: (string-ascii 50),
    is-active: bool,
    total-redeemed: uint,
    created-by: principal
  }
)

(define-map customer-rewards
  { customer-id: uint, reward-id: uint }
  {
    redeemed-at: uint,
    used-at: (optional uint),
    status: (string-ascii 20)
  }
)

(define-map customer-lookup
  { wallet: principal }
  { customer-id: uint }
)

(define-map engagement-metrics
  { event-id: uint }
  {
    total-feedback: uint,
    average-rating: uint,
    total-customers: uint,
    repeat-customers: uint,
    recommendation-rate: uint
  }
)

;; Public Functions

;; Register as a customer
(define-public (register-customer (email (optional (string-ascii 100))) (name (optional (string-ascii 100))) (preferred-categories (list 5 (string-ascii 50))))
  (let
    (
      (customer-id (+ (var-get customer-counter) u1))
    )
    (asserts! (is-none (map-get? customer-lookup { wallet: tx-sender })) ERR-CUSTOMER-NOT-FOUND)

    (map-set customer-profiles
      { customer-id: customer-id }
      {
        wallet: tx-sender,
        email: email,
        name: name,
        total-visits: u0,
        total-spent: u0,
        loyalty-points: u0,
        preferred-categories: preferred-categories,
        registration-date: block-height,
        last-visit: u0
      }
    )

    (map-set customer-lookup
      { wallet: tx-sender }
      { customer-id: customer-id }
    )

    (var-set customer-counter customer-id)
    (ok customer-id)
  )
)

;; Submit feedback for an event
(define-public (submit-feedback (event-id uint) (vendor-id (optional uint)) (venue-id uint) (overall-rating uint) (venue-rating uint) (vendor-rating (optional uint)) (comments (string-ascii 1000)) (categories (list 5 (string-ascii 50))) (would-recommend bool))
  (let
    (
      (customer-lookup-data (unwrap! (map-get? customer-lookup { wallet: tx-sender }) ERR-CUSTOMER-NOT-FOUND))
      (customer-id (get customer-id customer-lookup-data))
      (feedback-id (+ (var-get feedback-counter) u1))
    )
    (asserts! (and (>= overall-rating u1) (<= overall-rating u5)) ERR-INVALID-RATING)
    (asserts! (and (>= venue-rating u1) (<= venue-rating u5)) ERR-INVALID-RATING)

    ;; Validate vendor rating if provided
    (match vendor-rating
      rating (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-RATING)
      true
    )

    (map-set customer-feedback
      { feedback-id: feedback-id }
      {
        customer-id: customer-id,
        event-id: event-id,
        vendor-id: vendor-id,
        venue-id: venue-id,
        overall-rating: overall-rating,
        venue-rating: venue-rating,
        vendor-rating: vendor-rating,
        comments: comments,
        categories: categories,
        would-recommend: would-recommend,
        submitted-at: block-height,
        is-verified: false
      }
    )

    ;; Award loyalty points for feedback
    (award-loyalty-points customer-id u10)

    ;; Update engagement metrics
    (update-engagement-metrics event-id overall-rating would-recommend)

    (var-set feedback-counter feedback-id)
    (ok feedback-id)
  )
)

;; Check in to an event
(define-public (check-in-event (event-id uint))
  (let
    (
      (customer-lookup-data (unwrap! (map-get? customer-lookup { wallet: tx-sender }) ERR-CUSTOMER-NOT-FOUND))
      (customer-id (get customer-id customer-lookup-data))
      (customer (unwrap! (map-get? customer-profiles { customer-id: customer-id }) ERR-CUSTOMER-NOT-FOUND))
    )
    (map-set event-reviews
      { event-id: event-id, customer-id: customer-id }
      {
        attendance-confirmed: true,
        check-in-time: (some block-height),
        check-out-time: none,
        products-purchased: (list),
        total-spent: u0,
        favorite-vendor: none
      }
    )

    ;; Update customer visit count
    (map-set customer-profiles
      { customer-id: customer-id }
      (merge customer {
        total-visits: (+ (get total-visits customer) u1),
        last-visit: block-height
      })
    )

    ;; Award check-in points
    (award-loyalty-points customer-id u5)

    (ok true)
  )
)

;; Record purchase during event
(define-public (record-purchase (event-id uint) (vendor-id uint) (amount-spent uint) (products (list 10 (string-ascii 100))))
  (let
    (
      (customer-lookup-data (unwrap! (map-get? customer-lookup { wallet: tx-sender }) ERR-CUSTOMER-NOT-FOUND))
      (customer-id (get customer-id customer-lookup-data))
      (customer (unwrap! (map-get? customer-profiles { customer-id: customer-id }) ERR-CUSTOMER-NOT-FOUND))
      (event-review-key { event-id: event-id, customer-id: customer-id })
      (current-review (default-to {
        attendance-confirmed: false,
        check-in-time: none,
        check-out-time: none,
        products-purchased: (list),
        total-spent: u0,
        favorite-vendor: none
      } (map-get? event-reviews event-review-key)))
    )

    ;; Update event review with purchase info
    (map-set event-reviews
      event-review-key
      (merge current-review {
        products-purchased: products,
        total-spent: (+ (get total-spent current-review) amount-spent),
        favorite-vendor: (some vendor-id)
      })
    )

    ;; Update customer total spent
    (map-set customer-profiles
      { customer-id: customer-id }
      (merge customer {
        total-spent: (+ (get total-spent customer) amount-spent)
      })
    )

    ;; Award purchase points (1 point per dollar spent)
    (award-loyalty-points customer-id amount-spent)

    (ok true)
  )
)

;; Create loyalty reward (admin function)
(define-public (create-reward (name (string-ascii 100)) (description (string-ascii 500)) (points-required uint) (reward-type (string-ascii 50)))
  (let
    (
      (reward-id (+ (var-get reward-counter) u1))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set loyalty-rewards
      { reward-id: reward-id }
      {
        name: name,
        description: description,
        points-required: points-required,
        reward-type: reward-type,
        is-active: true,
        total-redeemed: u0,
        created-by: tx-sender
      }
    )

    (var-set reward-counter reward-id)
    (ok reward-id)
  )
)

;; Redeem loyalty reward
(define-public (redeem-reward (reward-id uint))
  (let
    (
      (customer-lookup-data (unwrap! (map-get? customer-lookup { wallet: tx-sender }) ERR-CUSTOMER-NOT-FOUND))
      (customer-id (get customer-id customer-lookup-data))
      (customer (unwrap! (map-get? customer-profiles { customer-id: customer-id }) ERR-CUSTOMER-NOT-FOUND))
      (reward (unwrap! (map-get? loyalty-rewards { reward-id: reward-id }) ERR-REWARD-NOT-FOUND))
    )
    (asserts! (get is-active reward) ERR-REWARD-NOT-FOUND)
    (asserts! (>= (get loyalty-points customer) (get points-required reward)) ERR-INSUFFICIENT-POINTS)

    ;; Deduct points
    (map-set customer-profiles
      { customer-id: customer-id }
      (merge customer {
        loyalty-points: (- (get loyalty-points customer) (get points-required reward))
      })
    )

    ;; Record redemption
    (map-set customer-rewards
      { customer-id: customer-id, reward-id: reward-id }
      {
        redeemed-at: block-height,
        used-at: none,
        status: "redeemed"
      }
    )

    ;; Update reward stats
    (map-set loyalty-rewards
      { reward-id: reward-id }
      (merge reward {
        total-redeemed: (+ (get total-redeemed reward) u1)
      })
    )

    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-customer (customer-id uint))
  (map-get? customer-profiles { customer-id: customer-id })
)

(define-read-only (get-customer-by-wallet (wallet principal))
  (match (map-get? customer-lookup { wallet: wallet })
    lookup-data (map-get? customer-profiles { customer-id: (get customer-id lookup-data) })
    none
  )
)

(define-read-only (get-feedback (feedback-id uint))
  (map-get? customer-feedback { feedback-id: feedback-id })
)

(define-read-only (get-event-review (event-id uint) (customer-id uint))
  (map-get? event-reviews { event-id: event-id, customer-id: customer-id })
)

(define-read-only (get-reward (reward-id uint))
  (map-get? loyalty-rewards { reward-id: reward-id })
)

(define-read-only (get-engagement-metrics (event-id uint))
  (default-to {
    total-feedback: u0,
    average-rating: u0,
    total-customers: u0,
    repeat-customers: u0,
    recommendation-rate: u0
  } (map-get? engagement-metrics { event-id: event-id }))
)

(define-read-only (get-total-customers)
  (var-get customer-counter)
)

(define-read-only (get-total-feedback)
  (var-get feedback-counter)
)

;; Private Functions

(define-private (award-loyalty-points (customer-id uint) (points uint))
  (let
    (
      (customer (unwrap-panic (map-get? customer-profiles { customer-id: customer-id })))
    )
    (map-set customer-profiles
      { customer-id: customer-id }
      (merge customer {
        loyalty-points: (+ (get loyalty-points customer) points)
      })
    )
  )
)

(define-private (update-engagement-metrics (event-id uint) (rating uint) (would-recommend bool))
  (let
    (
      (current-metrics (default-to {
        total-feedback: u0,
        average-rating: u0,
        total-customers: u0,
        repeat-customers: u0,
        recommendation-rate: u0
      } (map-get? engagement-metrics { event-id: event-id })))
      (new-total-feedback (+ (get total-feedback current-metrics) u1))
      (new-average-rating (/ (+ (* (get average-rating current-metrics) (get total-feedback current-metrics)) rating) new-total-feedback))
      (new-recommendation-rate (if would-recommend
        (/ (+ (* (get recommendation-rate current-metrics) (get total-feedback current-metrics)) u100) new-total-feedback)
        (/ (* (get recommendation-rate current-metrics) (get total-feedback current-metrics)) new-total-feedback)
      ))
    )
    (map-set engagement-metrics
      { event-id: event-id }
      (merge current-metrics {
        total-feedback: new-total-feedback,
        average-rating: new-average-rating,
        recommendation-rate: new-recommendation-rate
      })
    )
  )
)
