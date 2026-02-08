;; Artisan Supply Chain Verification Contract
;; Authenticates raw material origins for jewelry, leather, and textiles

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-quantity (err u105))
(define-constant err-batch-not-active (err u106))
(define-constant err-supplier-not-verified (err u107))
(define-constant err-material-used (err u108))

;; Data Variables
(define-data-var material-id-nonce uint u0)
(define-data-var batch-id-nonce uint u0)
(define-data-var product-id-nonce uint u0)
(define-data-var transfer-id-nonce uint u0)

;; Data Maps

;; Supplier Registry
(define-map suppliers
  { supplier-address: principal }
  {
    name: (string-ascii 100),
    location: (string-ascii 100),
    specialization: (string-ascii 50),
    verified: bool,
    certification-count: uint,
    registration-block: uint,
    reputation-score: uint
  }
)

;; Material Registry
(define-map materials
  { material-id: uint }
  {
    material-type: (string-ascii 50),
    origin-location: (string-ascii 100),
    harvest-date: uint,
    supplier: principal,
    quantity: uint,
    unit: (string-ascii 20),
    quality-grade: (string-ascii 10),
    certification: (string-ascii 100),
    current-owner: principal,
    status: (string-ascii 20),
    registration-block: uint,
    used-in-batch: bool
  }
)

;; Batch Registry
(define-map batches
  { batch-id: uint }
  {
    batch-name: (string-ascii 100),
    creator: principal,
    material-type: (string-ascii 50),
    total-quantity: uint,
    unit: (string-ascii 20),
    status: (string-ascii 20),
    current-owner: principal,
    creation-block: uint,
    processing-stage: (string-ascii 50),
    certification-hash: (string-ascii 64)
  }
)

;; Batch Materials Mapping
(define-map batch-materials
  { batch-id: uint, material-id: uint }
  {
    quantity-used: uint,
    added-at-block: uint
  }
)

;; Product Registry
(define-map products
  { product-id: uint }
  {
    product-name: (string-ascii 100),
    product-type: (string-ascii 50),
    artisan: principal,
    batch-id: uint,
    creation-date: uint,
    verification-code: (string-ascii 64),
    status: (string-ascii 20),
    current-owner: principal,
    registration-block: uint
  }
)

;; Transfer History
(define-map transfers
  { transfer-id: uint }
  {
    entity-type: (string-ascii 20),
    entity-id: uint,
    from: principal,
    to: principal,
    transfer-block: uint,
    notes: (string-ascii 200)
  }
)

;; Certifications
(define-map certifications
  { supplier: principal, cert-id: uint }
  {
    cert-type: (string-ascii 50),
    issuer: (string-ascii 100),
    issue-date: uint,
    expiry-date: uint,
    cert-hash: (string-ascii 64),
    active: bool
  }
)

;; Processing History
(define-map processing-logs
  { batch-id: uint, log-id: uint }
  {
    stage: (string-ascii 50),
    processor: principal,
    process-date: uint,
    notes: (string-ascii 200)
  }
)

;; Read-only Functions

(define-read-only (get-supplier (supplier-address principal))
  (map-get? suppliers { supplier-address: supplier-address })
)

(define-read-only (get-material (material-id uint))
  (map-get? materials { material-id: material-id })
)

(define-read-only (get-batch (batch-id uint))
  (map-get? batches { batch-id: batch-id })
)

(define-read-only (get-product (product-id uint))
  (map-get? products { product-id: product-id })
)

(define-read-only (get-transfer (transfer-id uint))
  (map-get? transfers { transfer-id: transfer-id })
)

(define-read-only (get-batch-material (batch-id uint) (material-id uint))
  (map-get? batch-materials { batch-id: batch-id, material-id: material-id })
)

(define-read-only (get-certification (supplier principal) (cert-id uint))
  (map-get? certifications { supplier: supplier, cert-id: cert-id })
)

(define-read-only (get-processing-log (batch-id uint) (log-id uint))
  (map-get? processing-logs { batch-id: batch-id, log-id: log-id })
)

(define-read-only (get-material-id-nonce)
  (ok (var-get material-id-nonce))
)

(define-read-only (get-batch-id-nonce)
  (ok (var-get batch-id-nonce))
)

(define-read-only (get-product-id-nonce)
  (ok (var-get product-id-nonce))
)

(define-read-only (verify-supplier (supplier-address principal))
  (match (get-supplier supplier-address)
    supplier-data (ok (get verified supplier-data))
    (err err-not-found)
  )
)

(define-read-only (verify-material-origin (material-id uint))
  (match (get-material material-id)
    material-data
      (match (get-supplier (get supplier material-data))
        supplier-data
          (ok {
            material-type: (get material-type material-data),
            origin: (get origin-location material-data),
            supplier-name: (get name supplier-data),
            supplier-verified: (get verified supplier-data),
            certification: (get certification material-data)
          })
        (err err-not-found)
      )
    (err err-not-found)
  )
)

;; Public Functions

(define-public (register-supplier 
    (name (string-ascii 100))
    (location (string-ascii 100))
    (specialization (string-ascii 50))
  )
  (let
    (
      (supplier-data {
        name: name,
        location: location,
        specialization: specialization,
        verified: false,
        certification-count: u0,
        registration-block: stacks-block-height,
        reputation-score: u0
      })
    )
    (asserts! (is-none (get-supplier tx-sender)) err-already-exists)
    (map-set suppliers { supplier-address: tx-sender } supplier-data)
    (ok true)
  )
)

(define-public (verify-supplier-status (supplier-address principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (get-supplier supplier-address)
      supplier-data
        (begin
          (map-set suppliers
            { supplier-address: supplier-address }
            (merge supplier-data { verified: true })
          )
          (ok true)
        )
      err-not-found
    )
  )
)

(define-public (register-material
    (material-type (string-ascii 50))
    (origin-location (string-ascii 100))
    (harvest-date uint)
    (quantity uint)
    (unit (string-ascii 20))
    (quality-grade (string-ascii 10))
    (certification (string-ascii 100))
  )
  (let
    (
      (new-material-id (+ (var-get material-id-nonce) u1))
      (supplier-info (unwrap! (get-supplier tx-sender) err-not-found))
    )
    (asserts! (get verified supplier-info) err-supplier-not-verified)
    (asserts! (> quantity u0) err-invalid-quantity)
    (map-set materials
      { material-id: new-material-id }
      {
        material-type: material-type,
        origin-location: origin-location,
        harvest-date: harvest-date,
        supplier: tx-sender,
        quantity: quantity,
        unit: unit,
        quality-grade: quality-grade,
        certification: certification,
        current-owner: tx-sender,
        status: "registered",
        registration-block: stacks-block-height,
        used-in-batch: false
      }
    )
    (var-set material-id-nonce new-material-id)
    (ok new-material-id)
  )
)

(define-public (create-batch
    (batch-name (string-ascii 100))
    (material-type (string-ascii 50))
    (unit (string-ascii 20))
    (certification-hash (string-ascii 64))
  )
  (let
    (
      (new-batch-id (+ (var-get batch-id-nonce) u1))
    )
    (map-set batches
      { batch-id: new-batch-id }
      {
        batch-name: batch-name,
        creator: tx-sender,
        material-type: material-type,
        total-quantity: u0,
        unit: unit,
        status: "active",
        current-owner: tx-sender,
        creation-block: stacks-block-height,
        processing-stage: "raw",
        certification-hash: certification-hash
      }
    )
    (var-set batch-id-nonce new-batch-id)
    (ok new-batch-id)
  )
)

(define-public (add-material-to-batch
    (batch-id uint)
    (material-id uint)
    (quantity-used uint)
  )
  (let
    (
      (batch-data (unwrap! (get-batch batch-id) err-not-found))
      (material-data (unwrap! (get-material material-id) err-not-found))
    )
    (asserts! (is-eq (get current-owner batch-data) tx-sender) err-unauthorized)
    (asserts! (is-eq (get current-owner material-data) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status batch-data) "active") err-batch-not-active)
    (asserts! (not (get used-in-batch material-data)) err-material-used)
    (asserts! (>= (get quantity material-data) quantity-used) err-invalid-quantity)
    (asserts! (> quantity-used u0) err-invalid-quantity)
    (map-set batch-materials
      { batch-id: batch-id, material-id: material-id }
      {
        quantity-used: quantity-used,
        added-at-block: stacks-block-height
      }
    )
    (map-set materials
      { material-id: material-id }
      (merge material-data { used-in-batch: true })
    )
    (map-set batches
      { batch-id: batch-id }
      (merge batch-data { total-quantity: (+ (get total-quantity batch-data) quantity-used) })
    )
    (ok true)
  )
)

(define-public (process-batch
    (batch-id uint)
    (new-stage (string-ascii 50))
    (notes (string-ascii 200))
    (log-id uint)
  )
  (let
    (
      (batch-data (unwrap! (get-batch batch-id) err-not-found))
    )
    (asserts! (is-eq (get current-owner batch-data) tx-sender) err-unauthorized)
    (map-set batches
      { batch-id: batch-id }
      (merge batch-data { processing-stage: new-stage })
    )
    (map-set processing-logs
      { batch-id: batch-id, log-id: log-id }
      {
        stage: new-stage,
        processor: tx-sender,
        process-date: stacks-block-height,
        notes: notes
      }
    )
    (ok true)
  )
)

(define-public (register-product
    (product-name (string-ascii 100))
    (product-type (string-ascii 50))
    (batch-id uint)
    (verification-code (string-ascii 64))
  )
  (let
    (
      (new-product-id (+ (var-get product-id-nonce) u1))
      (batch-data (unwrap! (get-batch batch-id) err-not-found))
    )
    (asserts! (is-eq (get current-owner batch-data) tx-sender) err-unauthorized)
    (map-set products
      { product-id: new-product-id }
      {
        product-name: product-name,
        product-type: product-type,
        artisan: tx-sender,
        batch-id: batch-id,
        creation-date: stacks-block-height,
        verification-code: verification-code,
        status: "registered",
        current-owner: tx-sender,
        registration-block: stacks-block-height
      }
    )
    (map-set batches
      { batch-id: batch-id }
      (merge batch-data { status: "completed" })
    )
    (var-set product-id-nonce new-product-id)
    (ok new-product-id)
  )
)

(define-public (transfer-material
    (material-id uint)
    (recipient principal)
    (notes (string-ascii 200))
  )
  (let
    (
      (material-data (unwrap! (get-material material-id) err-not-found))
      (new-transfer-id (+ (var-get transfer-id-nonce) u1))
    )
    (asserts! (is-eq (get current-owner material-data) tx-sender) err-unauthorized)
    (map-set materials
      { material-id: material-id }
      (merge material-data { current-owner: recipient })
    )
    (map-set transfers
      { transfer-id: new-transfer-id }
      {
        entity-type: "material",
        entity-id: material-id,
        from: tx-sender,
        to: recipient,
        transfer-block: stacks-block-height,
        notes: notes
      }
    )
    (var-set transfer-id-nonce new-transfer-id)
    (ok new-transfer-id)
  )
)

(define-public (transfer-batch
    (batch-id uint)
    (recipient principal)
    (notes (string-ascii 200))
  )
  (let
    (
      (batch-data (unwrap! (get-batch batch-id) err-not-found))
      (new-transfer-id (+ (var-get transfer-id-nonce) u1))
    )
    (asserts! (is-eq (get current-owner batch-data) tx-sender) err-unauthorized)
    (map-set batches
      { batch-id: batch-id }
      (merge batch-data { current-owner: recipient })
    )
    (map-set transfers
      { transfer-id: new-transfer-id }
      {
        entity-type: "batch",
        entity-id: batch-id,
        from: tx-sender,
        to: recipient,
        transfer-block: stacks-block-height,
        notes: notes
      }
    )
    (var-set transfer-id-nonce new-transfer-id)
    (ok new-transfer-id)
  )
)

(define-public (transfer-product
    (product-id uint)
    (recipient principal)
    (notes (string-ascii 200))
  )
  (let
    (
      (product-data (unwrap! (get-product product-id) err-not-found))
      (new-transfer-id (+ (var-get transfer-id-nonce) u1))
    )
    (asserts! (is-eq (get current-owner product-data) tx-sender) err-unauthorized)
    (map-set products
      { product-id: product-id }
      (merge product-data { current-owner: recipient })
    )
    (map-set transfers
      { transfer-id: new-transfer-id }
      {
        entity-type: "product",
        entity-id: product-id,
        from: tx-sender,
        to: recipient,
        transfer-block: stacks-block-height,
        notes: notes
      }
    )
    (var-set transfer-id-nonce new-transfer-id)
    (ok new-transfer-id)
  )
)

(define-public (add-certification
    (cert-id uint)
    (cert-type (string-ascii 50))
    (issuer (string-ascii 100))
    (issue-date uint)
    (expiry-date uint)
    (cert-hash (string-ascii 64))
  )
  (let
    (
      (supplier-data (unwrap! (get-supplier tx-sender) err-not-found))
    )
    (map-set certifications
      { supplier: tx-sender, cert-id: cert-id }
      {
        cert-type: cert-type,
        issuer: issuer,
        issue-date: issue-date,
        expiry-date: expiry-date,
        cert-hash: cert-hash,
        active: true
      }
    )
    (map-set suppliers
      { supplier-address: tx-sender }
      (merge supplier-data { certification-count: (+ (get certification-count supplier-data) u1) })
    )
    (ok true)
  )
)

(define-public (update-material-status
    (material-id uint)
    (new-status (string-ascii 20))
  )
  (let
    (
      (material-data (unwrap! (get-material material-id) err-not-found))
    )
    (asserts! (is-eq (get current-owner material-data) tx-sender) err-unauthorized)
    (map-set materials
      { material-id: material-id }
      (merge material-data { status: new-status })
    )
    (ok true)
  )
)

(define-public (update-batch-status
    (batch-id uint)
    (new-status (string-ascii 20))
  )
  (let
    (
      (batch-data (unwrap! (get-batch batch-id) err-not-found))
    )
    (asserts! (is-eq (get current-owner batch-data) tx-sender) err-unauthorized)
    (map-set batches
      { batch-id: batch-id }
      (merge batch-data { status: new-status })
    )
    (ok true)
  )
)

(define-public (update-product-status
    (product-id uint)
    (new-status (string-ascii 20))
  )
  (let
    (
      (product-data (unwrap! (get-product product-id) err-not-found))
    )
    (asserts! (is-eq (get current-owner product-data) tx-sender) err-unauthorized)
    (map-set products
      { product-id: product-id }
      (merge product-data { status: new-status })
    )
    (ok true)
  )
)

(define-public (update-supplier-reputation
    (supplier-address principal)
    (new-score uint)
  )
  (let
    (
      (supplier-data (unwrap! (get-supplier supplier-address) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set suppliers
      { supplier-address: supplier-address }
      (merge supplier-data { reputation-score: new-score })
    )
    (ok true)
  )
)

;; title: artisan-verification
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

