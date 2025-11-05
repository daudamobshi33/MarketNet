;; MarketNet - Community Marketplace Smart Contract
;; A decentralized marketplace for local verified vendors

;; Constants
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_PARAMS (err u103))
(define-constant ERR_INSUFFICIENT_FUNDS (err u104))
(define-constant ERR_VENDOR_NOT_VERIFIED (err u105))
(define-constant ERR_PRODUCT_UNAVAILABLE (err u106))
(define-constant ERR_INVALID_RATING (err u107))

;; Contract owner
(define-data-var contract-owner principal tx-sender)
(define-data-var commission-rate uint u500) ;; 5% = 500 basis points
(define-data-var next-vendor-id uint u1)
(define-data-var next-product-id uint u1)
(define-data-var next-order-id uint u1)
(define-data-var next-review-id uint u1)

;; Data structures
(define-map vendors
  { vendor-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    description: (string-ascii 500),
    contact-info: (string-ascii 200),
    verified: bool,
    reputation-score: uint,
    total-reviews: uint,
    total-sales: uint,
    commission-earned: uint,
    active: bool,
    created-at: uint
  }
)

(define-map vendor-by-owner { owner: principal } { vendor-id: uint })

(define-map products
  { product-id: uint }
  {
    vendor-id: uint,
    name: (string-ascii 100),
    description: (string-ascii 500),
    category: (string-ascii 50),
    price: uint,
    stock: uint,
    active: bool,
    created-at: uint
  }
)

(define-map orders
  { order-id: uint }
  {
    buyer: principal,
    vendor-id: uint,
    product-id: uint,
    quantity: uint,
    total-amount: uint,
    commission-amount: uint,
    status: (string-ascii 20),
    created-at: uint,
    completed-at: (optional uint)
  }
)

(define-map reviews
  { review-id: uint }
  {
    reviewer: principal,
    vendor-id: uint,
    order-id: uint,
    rating: uint,
    comment: (string-ascii 500),
    verified: bool,
    created-at: uint
  }
)

;; Private functions
(define-private (is-contract-owner)
  (is-eq tx-sender (var-get contract-owner))
)

(define-private (calculate-commission (amount uint))
  (/ (* amount (var-get commission-rate)) u10000)
)

(define-private (update-vendor-reputation (vendor-id uint) (new-rating uint))
  (match (map-get? vendors { vendor-id: vendor-id })
    vendor
    (let (
      (current-score (get reputation-score vendor))
      (current-reviews (get total-reviews vendor))
      (new-total-reviews (+ current-reviews u1))
      (new-score (/ (+ (* current-score current-reviews) new-rating) new-total-reviews))
    )
      (map-set vendors { vendor-id: vendor-id }
        (merge vendor {
          reputation-score: new-score,
          total-reviews: new-total-reviews
        })
      )
      (ok true)
    )
    ERR_NOT_FOUND
  )
)

;; Public functions - Vendor Management
(define-public (register-vendor (name (string-ascii 100)) (description (string-ascii 500)) (contact-info (string-ascii 200)))
  (let (
    (vendor-id (var-get next-vendor-id))
  )
    (asserts! (is-none (map-get? vendor-by-owner { owner: tx-sender })) ERR_ALREADY_EXISTS)
    (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
    (asserts! (> (len contact-info) u0) ERR_INVALID_PARAMS)
    
    (map-set vendors { vendor-id: vendor-id }
      {
        owner: tx-sender,
        name: name,
        description: description,
        contact-info: contact-info,
        verified: false,
        reputation-score: u0,
        total-reviews: u0,
        total-sales: u0,
        commission-earned: u0,
        active: true,
        created-at: stacks-block-height
      }
    )
    
    (map-set vendor-by-owner { owner: tx-sender } { vendor-id: vendor-id })
    (var-set next-vendor-id (+ vendor-id u1))
    (ok vendor-id)
  )
)

(define-public (verify-vendor (vendor-id uint))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (match (map-get? vendors { vendor-id: vendor-id })
      vendor
      (begin
        (map-set vendors { vendor-id: vendor-id }
          (merge vendor { verified: true })
        )
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

(define-public (update-vendor-profile (name (string-ascii 100)) (description (string-ascii 500)) (contact-info (string-ascii 200)))
  (match (map-get? vendor-by-owner { owner: tx-sender })
    vendor-data
    (let (
      (vendor-id (get vendor-id vendor-data))
    )
      (match (map-get? vendors { vendor-id: vendor-id })
        vendor
        (begin
          (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
          (asserts! (> (len contact-info) u0) ERR_INVALID_PARAMS)
          (map-set vendors { vendor-id: vendor-id }
            (merge vendor {
              name: name,
              description: description,
              contact-info: contact-info
            })
          )
          (ok true)
        )
        ERR_NOT_FOUND
      )
    )
    ERR_NOT_FOUND
  )
)

(define-public (ban-vendor (vendor-id uint))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (match (map-get? vendors { vendor-id: vendor-id })
      vendor
      (begin
        (map-set vendors { vendor-id: vendor-id }
          (merge vendor { active: false })
        )
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

;; Public functions - Product Management
(define-public (add-product (name (string-ascii 100)) (description (string-ascii 500)) (category (string-ascii 50)) (price uint) (stock uint))
  (match (map-get? vendor-by-owner { owner: tx-sender })
    vendor-data
    (let (
      (vendor-id (get vendor-id vendor-data))
      (product-id (var-get next-product-id))
    )
      (match (map-get? vendors { vendor-id: vendor-id })
        vendor
        (begin
          (asserts! (get verified vendor) ERR_VENDOR_NOT_VERIFIED)
          (asserts! (get active vendor) ERR_VENDOR_NOT_VERIFIED)
          (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
          (asserts! (> price u0) ERR_INVALID_PARAMS)
          
          (map-set products { product-id: product-id }
            {
              vendor-id: vendor-id,
              name: name,
              description: description,
              category: category,
              price: price,
              stock: stock,
              active: true,
              created-at: stacks-block-height
            }
          )
          
          (var-set next-product-id (+ product-id u1))
          (ok product-id)
        )
        ERR_NOT_FOUND
      )
    )
    ERR_NOT_FOUND
  )
)

(define-public (update-product (product-id uint) (name (string-ascii 100)) (description (string-ascii 500)) (category (string-ascii 50)) (price uint) (stock uint))
  (match (map-get? products { product-id: product-id })
    product
    (match (map-get? vendor-by-owner { owner: tx-sender })
      vendor-data
      (let (
        (vendor-id (get vendor-id vendor-data))
      )
        (asserts! (is-eq (get vendor-id product) vendor-id) ERR_UNAUTHORIZED)
        (asserts! (> (len name) u0) ERR_INVALID_PARAMS)
        (asserts! (> price u0) ERR_INVALID_PARAMS)
        
        (map-set products { product-id: product-id }
          (merge product {
            name: name,
            description: description,
            category: category,
            price: price,
            stock: stock
          })
        )
        (ok true)
      )
      ERR_NOT_FOUND
    )
    ERR_NOT_FOUND
  )
)

;; Public functions - Order Management
(define-public (purchase-product (product-id uint) (quantity uint))
  (match (map-get? products { product-id: product-id })
    product
    (let (
      (vendor-id (get vendor-id product))
      (unit-price (get price product))
      (total-amount (* unit-price quantity))
      (commission-amount (calculate-commission total-amount))
      (vendor-amount (- total-amount commission-amount))
      (order-id (var-get next-order-id))
    )
      (asserts! (get active product) ERR_PRODUCT_UNAVAILABLE)
      (asserts! (>= (get stock product) quantity) ERR_PRODUCT_UNAVAILABLE)
      (asserts! (> quantity u0) ERR_INVALID_PARAMS)
      
      (match (map-get? vendors { vendor-id: vendor-id })
        vendor
        (begin
          (asserts! (get active vendor) ERR_VENDOR_NOT_VERIFIED)
          
          ;; Transfer STX from buyer to contract
          (try! (stx-transfer? total-amount tx-sender (as-contract tx-sender)))
          
          ;; Transfer vendor amount to vendor
          (try! (as-contract (stx-transfer? vendor-amount tx-sender (get owner vendor))))
          
          ;; Update product stock
          (map-set products { product-id: product-id }
            (merge product { stock: (- (get stock product) quantity) })
          )
          
          ;; Update vendor stats
          (map-set vendors { vendor-id: vendor-id }
            (merge vendor {
              total-sales: (+ (get total-sales vendor) u1),
              commission-earned: (+ (get commission-earned vendor) commission-amount)
            })
          )
          
          ;; Create order record
          (map-set orders { order-id: order-id }
            {
              buyer: tx-sender,
              vendor-id: vendor-id,
              product-id: product-id,
              quantity: quantity,
              total-amount: total-amount,
              commission-amount: commission-amount,
              status: "completed",
              created-at: stacks-block-height,
              completed-at: (some stacks-block-height)
            }
          )
          
          (var-set next-order-id (+ order-id u1))
          (ok order-id)
        )
        ERR_NOT_FOUND
      )
    )
    ERR_NOT_FOUND
  )
)

;; Public functions - Review System
(define-public (leave-review (order-id uint) (rating uint) (comment (string-ascii 500)))
  (match (map-get? orders { order-id: order-id })
    order
    (let (
      (review-id (var-get next-review-id))
      (vendor-id (get vendor-id order))
    )
      (asserts! (is-eq (get buyer order) tx-sender) ERR_UNAUTHORIZED)
      (asserts! (and (>= rating u1) (<= rating u5)) ERR_INVALID_RATING)
      (asserts! (is-eq (get status order) "completed") ERR_INVALID_PARAMS)
      
      (map-set reviews { review-id: review-id }
        {
          reviewer: tx-sender,
          vendor-id: vendor-id,
          order-id: order-id,
          rating: rating,
          comment: comment,
          verified: true,
          created-at: stacks-block-height
        }
      )
      
      (try! (update-vendor-reputation vendor-id rating))
      (var-set next-review-id (+ review-id u1))
      (ok review-id)
    )
    ERR_NOT_FOUND
  )
)

;; Admin functions
(define-public (set-commission-rate (new-rate uint))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (asserts! (<= new-rate u2000) ERR_INVALID_PARAMS) ;; Max 20%
    (var-set commission-rate new-rate)
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-vendor (vendor-id uint))
  (map-get? vendors { vendor-id: vendor-id })
)

(define-read-only (get-vendor-by-owner (owner principal))
  (match (map-get? vendor-by-owner { owner: owner })
    vendor-data
    (map-get? vendors { vendor-id: (get vendor-id vendor-data) })
    none
  )
)

(define-read-only (get-product (product-id uint))
  (map-get? products { product-id: product-id })
)

(define-read-only (get-order (order-id uint))
  (map-get? orders { order-id: order-id })
)

(define-read-only (get-review (review-id uint))
  (map-get? reviews { review-id: review-id })
)

(define-read-only (get-commission-rate)
  (var-get commission-rate)
)

(define-read-only (get-contract-stats)
  {
    total-vendors: (- (var-get next-vendor-id) u1),
    total-products: (- (var-get next-product-id) u1),
    total-orders: (- (var-get next-order-id) u1),
    total-reviews: (- (var-get next-review-id) u1),
    commission-rate: (var-get commission-rate)
  }
)

;; title: marketplace
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

