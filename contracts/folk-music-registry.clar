;; FolkNet - Blockchain Folk Music Registry Smart Contract
;; Preserve heritage through immutable blockchain technology
;; Version: 1.0.0

;; Constants and Error Codes
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-curator (err u105))
(define-constant err-already-verified (err u106))
(define-constant err-invalid-region (err u107))
(define-constant err-invalid-contributor (err u108))
(define-constant err-song-not-exists (err u109))
(define-constant err-contributor-exists (err u110))

;; Data Variables
(define-data-var next-song-id uint u1)
(define-data-var next-contributor-id uint u1)
(define-data-var next-region-id uint u1)
(define-data-var total-songs uint u0)
(define-data-var total-contributors uint u0)
(define-data-var total-regions uint u0)
(define-data-var contract-initialized bool false)

;; Data Maps
;; Songs Registry - Core data structure for folk music entries
(define-map songs
  { song-id: uint }
  {
    title: (string-ascii 200),
    description: (string-ascii 500),
    region: (string-ascii 100),
    cultural-origin: (string-ascii 100),
    musical-style: (string-ascii 100),
    historical-period: (string-ascii 100),
    language: (string-ascii 50),
    ipfs-hash: (string-ascii 100),
    registration-date: uint,
    registrant: principal,
    verified: bool,
    verification-count: uint,
    cultural-significance-score: uint,
    accessibility-level: (string-ascii 20),
    last-updated: uint
  }
)

;; Contributors Network - People involved in folk music preservation
(define-map contributors
  { contributor-id: uint }
  {
    name: (string-ascii 100),
    role: (string-ascii 50),
    bio: (string-ascii 300),
    region: (string-ascii 100),
    specialization: (string-ascii 100),
    contact-info: (string-ascii 200),
    registration-date: uint,
    verified: bool,
    total-contributions: uint,
    reputation-score: uint
  }
)

;; Regional Classifications - Geographic and cultural area definitions
(define-map regions
  { region-id: uint }
  {
    name: (string-ascii 100),
    country: (string-ascii 100),
    cultural-group: (string-ascii 100),
    description: (string-ascii 300),
    primary-language: (string-ascii 50),
    total-songs: uint,
    established-date: uint,
    active: bool
  }
)

;; Curators - Authorized cultural experts and validators
(define-map curators
  { curator-address: principal }
  {
    name: (string-ascii 100),
    organization: (string-ascii 150),
    specialization: (string-ascii 100),
    appointment-date: uint,
    active: bool,
    total-verifications: uint,
    expertise-areas: (list 5 (string-ascii 50))
  }
)

;; Song-Contributor Relationships - Many-to-many mapping
(define-map song-contributors
  { song-id: uint, contributor-id: uint }
  {
    relationship: (string-ascii 50),
    description: (string-ascii 200),
    contribution-date: uint,
    verified: bool
  }
)

;; Cultural Verification System - Community validation records
(define-map cultural-verifications
  { song-id: uint, verifier: principal }
  {
    verification-type: (string-ascii 30),
    cultural-accuracy: uint,
    historical-accuracy: uint,
    comments: (string-ascii 300),
    verification-date: uint,
    weight: uint
  }
)

;; Access Control Lists - Permissions management
(define-map access-permissions
  { user: principal }
  {
    can-register: bool,
    can-verify: bool,
    can-edit: bool,
    permission-level: uint,
    granted-by: principal,
    grant-date: uint
  }
)

;; Regional Statistics - Cultural preservation metrics
(define-map regional-statistics
  { region: (string-ascii 100) }
  {
    total-songs: uint,
    verified-songs: uint,
    total-contributors: uint,
    avg-cultural-significance: uint,
    last-activity: uint,
    preservation-priority: uint
  }
)

;; Events for off-chain indexing and notifications
(define-map contract-events
  { event-id: uint }
  {
    event-type: (string-ascii 30),
    related-id: uint,
    user: principal,
    timestamp: uint,
    metadata: (string-ascii 200)
  }
)

;; Helper Functions

;; Check if user is contract owner
(define-private (is-owner (user principal))
  (is-eq user contract-owner)
)

;; Check if user is an active curator
(define-private (is-curator (user principal))
  (match (map-get? curators { curator-address: user })
    curator (get active curator)
    false
  )
)

;; Check if user has specific permission
(define-private (has-permission (user principal) (permission-type (string-ascii 20)))
  (match (map-get? access-permissions { user: user })
    permissions
      (if (is-eq permission-type "register")
          (get can-register permissions)
          (if (is-eq permission-type "verify")
              (get can-verify permissions)
              (if (is-eq permission-type "edit")
                  (get can-edit permissions)
                  false
              )
          )
      )
    false
  )
)

;; Validate song input parameters
(define-private (validate-song-input 
    (title (string-ascii 200)) 
    (description (string-ascii 500))
    (region (string-ascii 100))
    (ipfs-hash (string-ascii 100))
  )
  (and 
    (> (len title) u0)
    (> (len description) u0)
    (> (len region) u0)
    (> (len ipfs-hash) u0)
  )
)

;; Calculate cultural significance score based on various factors
(define-private (calculate-significance-score 
    (verification-count uint)
    (regional-importance uint)
    (historical-value uint)
  )
  (+ (* verification-count u10) (* regional-importance u5) (* historical-value u3))
)

;; Public Functions

;; Initialize contract with basic setup
(define-public (initialize-contract)
  (begin
    (asserts! (is-owner tx-sender) err-owner-only)
    (asserts! (not (var-get contract-initialized)) err-already-exists)
    
    ;; Set contract owner as first curator
    (map-set curators
      { curator-address: contract-owner }
      {
        name: "Contract Owner",
        organization: "FolkNet Foundation",
        specialization: "System Administration",
        appointment-date: stacks-block-height,
        active: true,
        total-verifications: u0,
        expertise-areas: (list "administration" "system" "governance")
      }
    )
    
    ;; Grant full permissions to contract owner
    (map-set access-permissions
      { user: contract-owner }
      {
        can-register: true,
        can-verify: true,
        can-edit: true,
        permission-level: u100,
        granted-by: contract-owner,
        grant-date: stacks-block-height
      }
    )
    
    (var-set contract-initialized true)
    (ok true)
  )
)

;; Register a new folk song with comprehensive metadata
(define-public (register-song
    (title (string-ascii 200))
    (description (string-ascii 500))
    (region (string-ascii 100))
    (cultural-origin (string-ascii 100))
    (musical-style (string-ascii 100))
    (historical-period (string-ascii 100))
    (language (string-ascii 50))
    (ipfs-hash (string-ascii 100))
    (accessibility-level (string-ascii 20))
  )
  (let
    (
      (song-id (var-get next-song-id))
      (current-block stacks-block-height)
    )
    
    ;; Validate inputs
    (asserts! (validate-song-input title description region ipfs-hash) err-invalid-input)
    (asserts! (or (is-owner tx-sender) (has-permission tx-sender "register")) err-unauthorized)
    
    ;; Register the song
    (map-set songs
      { song-id: song-id }
      {
        title: title,
        description: description,
        region: region,
        cultural-origin: cultural-origin,
        musical-style: musical-style,
        historical-period: historical-period,
        language: language,
        ipfs-hash: ipfs-hash,
        registration-date: current-block,
        registrant: tx-sender,
        verified: false,
        verification-count: u0,
        cultural-significance-score: u0,
        accessibility-level: accessibility-level,
        last-updated: current-block
      }
    )
    
    ;; Update counters
    (var-set next-song-id (+ song-id u1))
    (var-set total-songs (+ (var-get total-songs) u1))
    
    ;; Update regional statistics
    (match (map-get? regional-statistics { region: region })
      stats
        (map-set regional-statistics
          { region: region }
          (merge stats { 
            total-songs: (+ (get total-songs stats) u1),
            last-activity: current-block
          })
        )
      ;; Create new regional entry if doesn't exist
      (map-set regional-statistics
        { region: region }
        {
          total-songs: u1,
          verified-songs: u0,
          total-contributors: u0,
          avg-cultural-significance: u0,
          last-activity: current-block,
          preservation-priority: u50
        }
      )
    )
    
    (print {
      event: "song-registered",
      song-id: song-id,
      title: title,
      registrant: tx-sender,
      block: current-block
    })
    
    (ok song-id)
  )
)

;; Add a contributor to the folk music preservation network
(define-public (register-contributor
    (name (string-ascii 100))
    (role (string-ascii 50))
    (bio (string-ascii 300))
    (region (string-ascii 100))
    (specialization (string-ascii 100))
    (contact-info (string-ascii 200))
  )
  (let
    (
      (contributor-id (var-get next-contributor-id))
      (current-block stacks-block-height)
    )
    
    ;; Basic validation
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len role) u0) err-invalid-input)
    
    ;; Register contributor
    (map-set contributors
      { contributor-id: contributor-id }
      {
        name: name,
        role: role,
        bio: bio,
        region: region,
        specialization: specialization,
        contact-info: contact-info,
        registration-date: current-block,
        verified: false,
        total-contributions: u0,
        reputation-score: u0
      }
    )
    
    ;; Update counters
    (var-set next-contributor-id (+ contributor-id u1))
    (var-set total-contributors (+ (var-get total-contributors) u1))
    
    (print {
      event: "contributor-registered",
      contributor-id: contributor-id,
      name: name,
      registrant: tx-sender,
      block: current-block
    })
    
    (ok contributor-id)
  )
)

;; Associate a contributor with a specific song
(define-public (add-song-contributor
    (song-id uint)
    (contributor-id uint)
    (relationship (string-ascii 50))
    (description (string-ascii 200))
  )
  (let
    (
      (current-block stacks-block-height)
    )
    
    ;; Verify song and contributor exist
    (asserts! (is-some (map-get? songs { song-id: song-id })) err-song-not-exists)
    (asserts! (is-some (map-get? contributors { contributor-id: contributor-id })) err-invalid-contributor)
    
    ;; Check if relationship already exists
    (asserts! (is-none (map-get? song-contributors { song-id: song-id, contributor-id: contributor-id })) err-contributor-exists)
    
    ;; Verify permissions
    (asserts! (or (is-owner tx-sender) (has-permission tx-sender "edit")) err-unauthorized)
    
    ;; Create relationship
    (map-set song-contributors
      { song-id: song-id, contributor-id: contributor-id }
      {
        relationship: relationship,
        description: description,
        contribution-date: current-block,
        verified: false
      }
    )
    
    ;; Update contributor statistics
    (match (map-get? contributors { contributor-id: contributor-id })
      contributor
        (begin
          (map-set contributors
            { contributor-id: contributor-id }
            (merge contributor {
              total-contributions: (+ (get total-contributions contributor) u1)
            })
          )
          true
        )
      false
    )
    
    (print {
      event: "contributor-added",
      song-id: song-id,
      contributor-id: contributor-id,
      relationship: relationship,
      block: current-block
    })
    
    (ok true)
  )
)

;; Verify cultural authenticity and accuracy of a folk song
(define-public (verify-song-authenticity
    (song-id uint)
    (verification-type (string-ascii 30))
    (cultural-accuracy uint)
    (historical-accuracy uint)
    (comments (string-ascii 300))
  )
  (let
    (
      (current-block stacks-block-height)
      (verification-weight (if (is-curator tx-sender) u10 u1))
    )
    
    ;; Verify song exists
    (asserts! (is-some (map-get? songs { song-id: song-id })) err-song-not-exists)
    
    ;; Check if already verified by this user
    (asserts! (is-none (map-get? cultural-verifications { song-id: song-id, verifier: tx-sender })) err-already-verified)
    
    ;; Verify user has verification permissions
    (asserts! (or (is-curator tx-sender) (has-permission tx-sender "verify")) err-unauthorized)
    
    ;; Validate accuracy scores (0-100)
    (asserts! (and (<= cultural-accuracy u100) (<= historical-accuracy u100)) err-invalid-input)
    
    ;; Record verification
    (map-set cultural-verifications
      { song-id: song-id, verifier: tx-sender }
      {
        verification-type: verification-type,
        cultural-accuracy: cultural-accuracy,
        historical-accuracy: historical-accuracy,
        comments: comments,
        verification-date: current-block,
        weight: verification-weight
      }
    )
    
    ;; Update song verification status
    (match (map-get? songs { song-id: song-id })
      song
        (let
          (
            (new-count (+ (get verification-count song) u1))
            (new-score (calculate-significance-score new-count cultural-accuracy historical-accuracy))
            (verified-status (if (>= new-count u3) true (get verified song)))
          )
          (begin
            (map-set songs
              { song-id: song-id }
              (merge song {
                verification-count: new-count,
                cultural-significance-score: new-score,
                verified: verified-status,
                last-updated: current-block
              })
            )
            true
          )
        )
      false
    )
    
    ;; Update curator statistics if applicable
    (if (is-curator tx-sender)
        (match (map-get? curators { curator-address: tx-sender })
          curator
            (map-set curators
              { curator-address: tx-sender }
              (merge curator {
                total-verifications: (+ (get total-verifications curator) u1)
              })
            )
          false
        )
        true
    )
    
    (print {
      event: "song-verified",
      song-id: song-id,
      verifier: tx-sender,
      cultural-accuracy: cultural-accuracy,
      historical-accuracy: historical-accuracy,
      weight: verification-weight,
      block: current-block
    })
    
    (ok true)
  )
)

;; Administrative function to add a new curator
(define-public (add-curator
    (curator-address principal)
    (name (string-ascii 100))
    (organization (string-ascii 150))
    (specialization (string-ascii 100))
    (expertise-areas (list 5 (string-ascii 50)))
  )
  (begin
    ;; Only owner or existing curators can add new curators
    (asserts! (or (is-owner tx-sender) (is-curator tx-sender)) err-unauthorized)
    
    ;; Check if already a curator
    (asserts! (is-none (map-get? curators { curator-address: curator-address })) err-already-exists)
    
    ;; Add curator
    (map-set curators
      { curator-address: curator-address }
      {
        name: name,
        organization: organization,
        specialization: specialization,
        appointment-date: stacks-block-height,
        active: true,
        total-verifications: u0,
        expertise-areas: expertise-areas
      }
    )
    
    ;; Grant verification permissions
    (map-set access-permissions
      { user: curator-address }
      {
        can-register: true,
        can-verify: true,
        can-edit: true,
        permission-level: u75,
        granted-by: tx-sender,
        grant-date: stacks-block-height
      }
    )
    
    (print {
      event: "curator-added",
      curator: curator-address,
      name: name,
      appointed-by: tx-sender,
      block: stacks-block-height
    })
    
    (ok true)
  )
)

;; Query Functions

;; Get comprehensive song details
(define-read-only (get-song-details (song-id uint))
  (map-get? songs { song-id: song-id })
)

;; Get contributor information
(define-read-only (get-contributor-details (contributor-id uint))
  (map-get? contributors { contributor-id: contributor-id })
)

;; Get curator information
(define-read-only (get-curator-details (curator-address principal))
  (map-get? curators { curator-address: curator-address })
)

;; Get regional statistics
(define-read-only (get-regional-statistics (region (string-ascii 100)))
  (map-get? regional-statistics { region: region })
)

;; Get song-contributor relationship
(define-read-only (get-song-contributor (song-id uint) (contributor-id uint))
  (map-get? song-contributors { song-id: song-id, contributor-id: contributor-id })
)

;; Get verification details
(define-read-only (get-verification-details (song-id uint) (verifier principal))
  (map-get? cultural-verifications { song-id: song-id, verifier: verifier })
)

;; Get user permissions
(define-read-only (get-user-permissions (user principal))
  (map-get? access-permissions { user: user })
)

;; Get contract statistics
(define-read-only (get-contract-statistics)
  {
    total-songs: (var-get total-songs),
    total-contributors: (var-get total-contributors),
    total-regions: (var-get total-regions),
    next-song-id: (var-get next-song-id),
    contract-initialized: (var-get contract-initialized)
  }
)

;; Check if song exists
(define-read-only (song-exists (song-id uint))
  (is-some (map-get? songs { song-id: song-id }))
)

;; Check if contributor exists
(define-read-only (contributor-exists (contributor-id uint))
  (is-some (map-get? contributors { contributor-id: contributor-id }))
)

;; Check if user is curator
(define-read-only (is-user-curator (user principal))
  (is-curator user)
)

;; Check if user is owner
(define-read-only (is-user-owner (user principal))
  (is-owner user)
)

;; title: folk-music-registry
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

