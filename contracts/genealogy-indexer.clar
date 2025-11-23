;; Genealogy Indexer Smart Contract
;; Digitize historical records, extract vital information, index documents, 
;; build searchable databases, and support ancestry research

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-DOCUMENT-NOT-FOUND (err u101))
(define-constant ERR-DOCUMENT-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-PARAMETERS (err u103))
(define-constant ERR-PERSON-NOT-FOUND (err u104))
(define-constant ERR-RELATIONSHIP-NOT-FOUND (err u105))
(define-constant ERR-SEARCH-FAILED (err u106))

;; Data Variables
(define-data-var document-counter uint u0)
(define-data-var person-counter uint u0)
(define-data-var relationship-counter uint u0)
(define-data-var total-records-digitized uint u0)

;; Data Maps

;; Historical document registry
(define-map documents
  { document-id: uint }
  {
    owner: principal,
    document-hash: (string-ascii 64),
    document-type: (string-ascii 50),
    source-location: (string-utf8 200),
    date-created: uint,
    date-digitized: uint,
    verified: bool,
    metadata-uri: (string-utf8 256)
  }
)

;; Person records extracted from documents
(define-map persons
  { person-id: uint }
  {
    full-name: (string-utf8 200),
    birth-date: uint,
    birth-place: (string-utf8 200),
    death-date: (optional uint),
    death-place: (optional (string-utf8 200)),
    gender: (string-ascii 10),
    source-document-id: uint,
    added-by: principal,
    timestamp: uint
  }
)

;; Family relationships
(define-map relationships
  { relationship-id: uint }
  {
    person1-id: uint,
    person2-id: uint,
    relationship-type: (string-ascii 20),
    source-document-id: uint,
    verified: bool,
    added-by: principal
  }
)

;; Index for searching by name
(define-map name-index
  { name-key: (string-utf8 200) }
  { person-ids: (list 100 uint) }
)

;; Index for searching by location
(define-map location-index
  { location-key: (string-utf8 200) }
  { person-ids: (list 100 uint) }
)

;; Document ownership tracking
(define-map user-documents
  { owner: principal }
  { document-ids: (list 200 uint) }
)

;; Verification tracking
(define-map verified-by
  { document-id: uint, verifier: principal }
  { verified-at: uint, notes: (string-utf8 500) }
)

;; Private Functions

;; Check if caller is contract owner
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

;; Validate document parameters
(define-private (validate-document-params (document-hash (string-ascii 64)) (document-type (string-ascii 50)))
  (and
    (> (len document-hash) u0)
    (> (len document-type) u0)
  )
)

;; Validate person parameters
(define-private (validate-person-params (full-name (string-utf8 200)) (birth-place (string-utf8 200)))
  (and
    (> (len full-name) u0)
    (> (len birth-place) u0)
  )
)

;; Public Functions

;; Register a new historical document
(define-public (register-document 
    (document-hash (string-ascii 64))
    (document-type (string-ascii 50))
    (source-location (string-utf8 200))
    (date-created uint)
    (metadata-uri (string-utf8 256)))
  (let
    (
      (new-document-id (+ (var-get document-counter) u1))
      (current-time block-height)
    )
    (asserts! (validate-document-params document-hash document-type) ERR-INVALID-PARAMETERS)
    (asserts! (is-none (map-get? documents { document-id: new-document-id })) ERR-DOCUMENT-ALREADY-EXISTS)
    
    ;; Store document
    (map-set documents
      { document-id: new-document-id }
      {
        owner: tx-sender,
        document-hash: document-hash,
        document-type: document-type,
        source-location: source-location,
        date-created: date-created,
        date-digitized: current-time,
        verified: false,
        metadata-uri: metadata-uri
      }
    )
    
    ;; Update user documents list
    (match (map-get? user-documents { owner: tx-sender })
      existing-docs
        (map-set user-documents
          { owner: tx-sender }
          { document-ids: (unwrap-panic (as-max-len? (append (get document-ids existing-docs) new-document-id) u200)) }
        )
      (map-set user-documents
        { owner: tx-sender }
        { document-ids: (list new-document-id) }
      )
    )
    
    ;; Update counters
    (var-set document-counter new-document-id)
    (var-set total-records-digitized (+ (var-get total-records-digitized) u1))
    
    (ok new-document-id)
  )
)

;; Add a person record extracted from a document
(define-public (add-person
    (full-name (string-utf8 200))
    (birth-date uint)
    (birth-place (string-utf8 200))
    (death-date (optional uint))
    (death-place (optional (string-utf8 200)))
    (gender (string-ascii 10))
    (source-document-id uint))
  (let
    (
      (new-person-id (+ (var-get person-counter) u1))
      (current-time block-height)
    )
    (asserts! (validate-person-params full-name birth-place) ERR-INVALID-PARAMETERS)
    (asserts! (is-some (map-get? documents { document-id: source-document-id })) ERR-DOCUMENT-NOT-FOUND)
    
    ;; Store person record
    (map-set persons
      { person-id: new-person-id }
      {
        full-name: full-name,
        birth-date: birth-date,
        birth-place: birth-place,
        death-date: death-date,
        death-place: death-place,
        gender: gender,
        source-document-id: source-document-id,
        added-by: tx-sender,
        timestamp: current-time
      }
    )
    
    ;; Update name index
    (match (map-get? name-index { name-key: full-name })
      existing-index
        (map-set name-index
          { name-key: full-name }
          { person-ids: (unwrap-panic (as-max-len? (append (get person-ids existing-index) new-person-id) u100)) }
        )
      (map-set name-index
        { name-key: full-name }
        { person-ids: (list new-person-id) }
      )
    )
    
    ;; Update location index
    (match (map-get? location-index { location-key: birth-place })
      existing-location
        (map-set location-index
          { location-key: birth-place }
          { person-ids: (unwrap-panic (as-max-len? (append (get person-ids existing-location) new-person-id) u100)) }
        )
      (map-set location-index
        { location-key: birth-place }
        { person-ids: (list new-person-id) }
      )
    )
    
    ;; Update counter
    (var-set person-counter new-person-id)
    
    (ok new-person-id)
  )
)

;; Create a relationship between two persons
(define-public (create-relationship
    (person1-id uint)
    (person2-id uint)
    (relationship-type (string-ascii 20))
    (source-document-id uint))
  (let
    (
      (new-relationship-id (+ (var-get relationship-counter) u1))
    )
    (asserts! (is-some (map-get? persons { person-id: person1-id })) ERR-PERSON-NOT-FOUND)
    (asserts! (is-some (map-get? persons { person-id: person2-id })) ERR-PERSON-NOT-FOUND)
    (asserts! (is-some (map-get? documents { document-id: source-document-id })) ERR-DOCUMENT-NOT-FOUND)
    
    ;; Store relationship
    (map-set relationships
      { relationship-id: new-relationship-id }
      {
        person1-id: person1-id,
        person2-id: person2-id,
        relationship-type: relationship-type,
        source-document-id: source-document-id,
        verified: false,
        added-by: tx-sender
      }
    )
    
    ;; Update counter
    (var-set relationship-counter new-relationship-id)
    
    (ok new-relationship-id)
  )
)

;; Verify a document
(define-public (verify-document (document-id uint) (notes (string-utf8 500)))
  (let
    (
      (document (unwrap! (map-get? documents { document-id: document-id }) ERR-DOCUMENT-NOT-FOUND))
      (current-time block-height)
    )
    ;; Update document verification status
    (map-set documents
      { document-id: document-id }
      (merge document { verified: true })
    )
    
    ;; Track verification
    (map-set verified-by
      { document-id: document-id, verifier: tx-sender }
      { verified-at: current-time, notes: notes }
    )
    
    (ok true)
  )
)

;; Verify a relationship
(define-public (verify-relationship (relationship-id uint))
  (let
    (
      (relationship (unwrap! (map-get? relationships { relationship-id: relationship-id }) ERR-RELATIONSHIP-NOT-FOUND))
    )
    ;; Update relationship verification status
    (map-set relationships
      { relationship-id: relationship-id }
      (merge relationship { verified: true })
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get document details
(define-read-only (get-document (document-id uint))
  (map-get? documents { document-id: document-id })
)

;; Get person details
(define-read-only (get-person (person-id uint))
  (map-get? persons { person-id: person-id })
)

;; Get relationship details
(define-read-only (get-relationship (relationship-id uint))
  (map-get? relationships { relationship-id: relationship-id })
)

;; Search persons by name
(define-read-only (search-by-name (name (string-utf8 200)))
  (map-get? name-index { name-key: name })
)

;; Search persons by location
(define-read-only (search-by-location (location (string-utf8 200)))
  (map-get? location-index { location-key: location })
)

;; Get user's documents
(define-read-only (get-user-documents (owner principal))
  (map-get? user-documents { owner: owner })
)

;; Get total records digitized
(define-read-only (get-total-records-digitized)
  (ok (var-get total-records-digitized))
)

;; Get document counter
(define-read-only (get-document-counter)
  (ok (var-get document-counter))
)

;; Get person counter
(define-read-only (get-person-counter)
  (ok (var-get person-counter))
)

;; Get relationship counter
(define-read-only (get-relationship-counter)
  (ok (var-get relationship-counter))
)

;; Get verification details
(define-read-only (get-verification (document-id uint) (verifier principal))
  (map-get? verified-by { document-id: document-id, verifier: verifier })
)


;; title: genealogy-indexer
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

