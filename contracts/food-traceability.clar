;; FoodChain - Blockchain Food Traceability Smart Contract
;; A comprehensive system for tracking food products from farm to plate

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-PRODUCT-NOT-FOUND (err u101))
(define-constant ERR-INVALID-STAGE (err u102))
(define-constant ERR-ALREADY-RECALLED (err u103))
(define-constant ERR-INVALID-QUALITY-SCORE (err u104))
(define-constant ERR-PRODUCT-RECALLED (err u105))
(define-constant ERR-INVALID-PARTICIPANT (err u106))

;; Supply chain stages
(define-constant STAGE-FARM u1)
(define-constant STAGE-PROCESSOR u2)
(define-constant STAGE-DISTRIBUTOR u3)
(define-constant STAGE-RETAILER u4)
(define-constant STAGE-CONSUMER u5)

;; Quality score ranges (1-100)
(define-constant MIN-QUALITY-SCORE u1)
(define-constant MAX-QUALITY-SCORE u100)

;; Data Variables
(define-data-var product-counter uint u0)
(define-data-var quality-check-counter uint u0)

;; Data Maps

;; Product information
(define-map products
  { product-id: uint }
  {
    name: (string-ascii 64),
    category: (string-ascii 32),
    origin-farm: (string-ascii 64),
    producer: principal,
    current-owner: principal,
    current-stage: uint,
    production-date: uint,
    expiry-date: uint,
    is-recalled: bool,
    certification: (string-ascii 64),
    total-quality-checks: uint,
    average-quality-score: uint
  }
)

;; Supply chain history for each product
(define-map supply-chain-history
  { product-id: uint, stage: uint }
  {
    participant: principal,
    location: (string-ascii 64),
    timestamp: uint,
    temperature: int,
    humidity: uint,
    notes: (string-ascii 128)
  }
)

;; Quality check records
(define-map quality-checks
  { check-id: uint }
  {
    product-id: uint,
    inspector: principal,
    quality-score: uint,
    check-type: (string-ascii 32),
    timestamp: uint,
    notes: (string-ascii 128),
    certification-valid: bool
  }
)

;; Authorized participants for each stage
(define-map authorized-participants
  { participant: principal }
  {
    stage: uint,
    company-name: (string-ascii 64),
    license-number: (string-ascii 32),
    is-active: bool
  }
)

;; Product recall information
(define-map product-recalls
  { product-id: uint }
  {
    recall-date: uint,
    reason: (string-ascii 128),
    recalled-by: principal,
    severity-level: uint
  }
)

;; Private Functions

(define-private (is-valid-stage (stage uint))
  (and (>= stage STAGE-FARM) (<= stage STAGE-CONSUMER))
)

(define-private (is-valid-quality-score (score uint))
  (and (>= score MIN-QUALITY-SCORE) (<= score MAX-QUALITY-SCORE))
)

(define-private (is-authorized-for-stage (participant principal) (stage uint))
  (match (map-get? authorized-participants { participant: participant })
    auth-data (and (is-eq (get stage auth-data) stage) (get is-active auth-data))
    false
  )
)

(define-private (update-product-quality-average (product-id uint) (new-score uint))
  (match (map-get? products { product-id: product-id })
    product-data
    (let
      (
        (current-checks (get total-quality-checks product-data))
        (current-average (get average-quality-score product-data))
        (new-total-checks (+ current-checks u1))
        (new-average (/ (+ (* current-average current-checks) new-score) new-total-checks))
      )
      (map-set products
        { product-id: product-id }
        (merge product-data {
          total-quality-checks: new-total-checks,
          average-quality-score: new-average
        })
      )
      (ok true)
    )
    ERR-PRODUCT-NOT-FOUND
  )
)

;; Public Functions

;; Register a new participant in the supply chain
(define-public (register-participant (stage uint) (company-name (string-ascii 64)) (license-number (string-ascii 32)))
  (begin
    (asserts! (is-valid-stage stage) ERR-INVALID-STAGE)
    (map-set authorized-participants
      { participant: tx-sender }
      {
        stage: stage,
        company-name: company-name,
        license-number: license-number,
        is-active: true
      }
    )
    (ok true)
  )
)

;; Register a new food product
(define-public (register-product
    (name (string-ascii 64))
    (category (string-ascii 32))
    (origin-farm (string-ascii 64))
    (production-date uint)
    (expiry-date uint)
    (certification (string-ascii 64))
    (initial-location (string-ascii 64))
    (initial-temp int)
    (initial-humidity uint)
  )
  (let
    (
      (new-product-id (+ (var-get product-counter) u1))
    )
    (asserts! (is-authorized-for-stage tx-sender STAGE-FARM) ERR-UNAUTHORIZED)
    (asserts! (< production-date expiry-date) ERR-INVALID-STAGE)
    
    ;; Create product record
    (map-set products
      { product-id: new-product-id }
      {
        name: name,
        category: category,
        origin-farm: origin-farm,
        producer: tx-sender,
        current-owner: tx-sender,
        current-stage: STAGE-FARM,
        production-date: production-date,
        expiry-date: expiry-date,
        is-recalled: false,
        certification: certification,
        total-quality-checks: u0,
        average-quality-score: u0
      }
    )
    
    ;; Record initial supply chain entry
    (map-set supply-chain-history
      { product-id: new-product-id, stage: STAGE-FARM }
      {
        participant: tx-sender,
        location: initial-location,
        timestamp: stacks-block-height,
        temperature: initial-temp,
        humidity: initial-humidity,
        notes: "Product registered at farm"
      }
    )
    
    ;; Update counter
    (var-set product-counter new-product-id)
    (ok new-product-id)
  )
)

;; Update product to next stage in supply chain
(define-public (update-product-stage
    (product-id uint)
    (new-stage uint)
    (location (string-ascii 64))
    (temperature int)
    (humidity uint)
    (notes (string-ascii 128))
  )
  (match (map-get? products { product-id: product-id })
    product-data
    (begin
      (asserts! (not (get is-recalled product-data)) ERR-PRODUCT-RECALLED)
      (asserts! (is-valid-stage new-stage) ERR-INVALID-STAGE)
      (asserts! (is-authorized-for-stage tx-sender new-stage) ERR-UNAUTHORIZED)
      (asserts! (> new-stage (get current-stage product-data)) ERR-INVALID-STAGE)
      
      ;; Update product stage and ownership
      (map-set products
        { product-id: product-id }
        (merge product-data {
          current-stage: new-stage,
          current-owner: tx-sender
        })
      )
      
      ;; Record supply chain history
      (map-set supply-chain-history
        { product-id: product-id, stage: new-stage }
        {
          participant: tx-sender,
          location: location,
          timestamp: stacks-block-height,
          temperature: temperature,
          humidity: humidity,
          notes: notes
        }
      )
      
      (ok true)
    )
    ERR-PRODUCT-NOT-FOUND
  )
)

;; Add quality check record
(define-public (add-quality-check
    (product-id uint)
    (quality-score uint)
    (check-type (string-ascii 32))
    (notes (string-ascii 128))
    (certification-valid bool)
  )
  (let
    (
      (new-check-id (+ (var-get quality-check-counter) u1))
    )
    (asserts! (is-valid-quality-score quality-score) ERR-INVALID-QUALITY-SCORE)
    (match (map-get? products { product-id: product-id })
      product-data
      (begin
        (asserts! (not (get is-recalled product-data)) ERR-PRODUCT-RECALLED)
        
        ;; Create quality check record
        (map-set quality-checks
          { check-id: new-check-id }
          {
            product-id: product-id,
            inspector: tx-sender,
            quality-score: quality-score,
            check-type: check-type,
            timestamp: stacks-block-height,
            notes: notes,
            certification-valid: certification-valid
          }
        )
        
        ;; Update product quality average
        (try! (update-product-quality-average product-id quality-score))
        
        ;; Update counter
        (var-set quality-check-counter new-check-id)
        (ok new-check-id)
      )
      ERR-PRODUCT-NOT-FOUND
    )
  )
)

;; Transfer product ownership
(define-public (transfer-ownership (product-id uint) (new-owner principal))
  (match (map-get? products { product-id: product-id })
    product-data
    (begin
      (asserts! (is-eq tx-sender (get current-owner product-data)) ERR-UNAUTHORIZED)
      (asserts! (not (get is-recalled product-data)) ERR-PRODUCT-RECALLED)
      
      (map-set products
        { product-id: product-id }
        (merge product-data { current-owner: new-owner })
      )
      (ok true)
    )
    ERR-PRODUCT-NOT-FOUND
  )
)

;; Initiate product recall
(define-public (initiate-recall
    (product-id uint)
    (reason (string-ascii 128))
    (severity-level uint)
  )
  (match (map-get? products { product-id: product-id })
    product-data
    (begin
      (asserts! (not (get is-recalled product-data)) ERR-ALREADY-RECALLED)
      
      ;; Mark product as recalled
      (map-set products
        { product-id: product-id }
        (merge product-data { is-recalled: true })
      )
      
      ;; Record recall information
      (map-set product-recalls
        { product-id: product-id }
        {
          recall-date: stacks-block-height,
          reason: reason,
          recalled-by: tx-sender,
          severity-level: severity-level
        }
      )
      
      (ok true)
    )
    ERR-PRODUCT-NOT-FOUND
  )
)

;; Deactivate participant
(define-public (deactivate-participant (participant principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (match (map-get? authorized-participants { participant: participant })
      participant-data
      (begin
        (map-set authorized-participants
          { participant: participant }
          (merge participant-data { is-active: false })
        )
        (ok true)
      )
      ERR-INVALID-PARTICIPANT
    )
  )
)

;; Read-Only Functions

;; Get product information
(define-read-only (get-product-info (product-id uint))
  (map-get? products { product-id: product-id })
)

;; Get supply chain history for a specific stage
(define-read-only (get-supply-chain-record (product-id uint) (stage uint))
  (map-get? supply-chain-history { product-id: product-id, stage: stage })
)

;; Get quality check information
(define-read-only (get-quality-check (check-id uint))
  (map-get? quality-checks { check-id: check-id })
)

;; Get participant information
(define-read-only (get-participant-info (participant principal))
  (map-get? authorized-participants { participant: participant })
)

;; Check if product is recalled
(define-read-only (is-product-recalled (product-id uint))
  (match (map-get? products { product-id: product-id })
    product-data (get is-recalled product-data)
    false
  )
)

;; Get recall information
(define-read-only (get-recall-info (product-id uint))
  (map-get? product-recalls { product-id: product-id })
)

;; Verify product authenticity
(define-read-only (verify-product (product-id uint))
  (match (map-get? products { product-id: product-id })
    product-data
    (ok {
      exists: true,
      is-recalled: (get is-recalled product-data),
      current-stage: (get current-stage product-data),
      producer: (get producer product-data),
      current-owner: (get current-owner product-data),
      average-quality: (get average-quality-score product-data)
    })
    (ok {
      exists: false,
      is-recalled: false,
      current-stage: u0,
      producer: CONTRACT-OWNER,
      current-owner: CONTRACT-OWNER,
      average-quality: u0
    })
  )
)

;; Get current product counter
(define-read-only (get-product-count)
  (var-get product-counter)
)

;; Get current quality check counter
(define-read-only (get-quality-check-count)
  (var-get quality-check-counter)
)

;; Check if participant is authorized for stage
(define-read-only (is-participant-authorized (participant principal) (stage uint))
  (is-authorized-for-stage participant stage)
)

;; title: food-traceability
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

