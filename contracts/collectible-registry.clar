;; title: collectible-registry
;; version: 1.0.0
;; summary: Mints sports memorabilia as NFTs, manages authenticity certificates and provenance, tracks athlete endorsements and signatures, and maintains collectible metadata.
;; description: A comprehensive NFT smart contract for tokenizing sports memorabilia with authenticity verification, athlete partnerships, and fractional ownership support.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-params (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-not-owner (err u105))
(define-constant err-not-athlete (err u106))
(define-constant err-already-verified (err u107))
(define-constant err-not-for-sale (err u108))
(define-constant err-insufficient-payment (err u109))

;; Token URI base
(define-constant uri-base "https://memorabilia.io/metadata/")

;; Collectible types
(define-constant type-jersey u1)
(define-constant type-equipment u2)
(define-constant type-card u3)
(define-constant type-photo u4)
(define-constant type-digital u5)

;; Data Variables
(define-data-var token-nonce uint u0)
(define-data-var total-minted uint u0)
(define-data-var total-verified uint u0)
(define-data-var athlete-nonce uint u0)

;; Data Maps

;; NFT ownership
(define-map token-owners
  { token-id: uint }
  { owner: principal }
)

;; Collectible metadata
(define-map collectibles
  { token-id: uint }
  {
    item-type: uint,
    sport: (string-ascii 50),
    item-name: (string-ascii 100),
    description: (string-ascii 500),
    year: uint,
    event: (string-ascii 100),
    certificate-hash: (buff 32),
    verified: bool,
    minted-at: uint,
    minter: principal
  }
)

;; Athlete registry
(define-map athletes
  { athlete-id: uint }
  {
    athlete-address: principal,
    athlete-name: (string-ascii 100),
    sport: (string-ascii 50),
    verified: bool,
    items-endorsed: uint,
    registered-at: uint
  }
)

;; Athlete endorsements
(define-map endorsements
  { token-id: uint, athlete-id: uint }
  {
    signed: bool,
    signature-hash: (buff 32),
    endorsed-at: uint,
    endorsement-note: (string-ascii 200)
  }
)

;; Marketplace listings
(define-map listings
  { token-id: uint }
  {
    seller: principal,
    price: uint,
    listed-at: uint,
    active: bool
  }
)

;; Fractional ownership
(define-map fractional-shares
  { token-id: uint, owner: principal }
  {
    shares: uint,
    acquired-at: uint
  }
)

;; Fractional collectible info
(define-map fractional-collectibles
  { token-id: uint }
  {
    total-shares: uint,
    available-shares: uint,
    share-price: uint,
    is-fractionalized: bool
  }
)

;; Provenance tracking
(define-map ownership-history
  { token-id: uint, sequence: uint }
  {
    previous-owner: principal,
    new-owner: principal,
    transferred-at: uint,
    price: uint
  }
)

;; Transfer sequence tracking
(define-map transfer-sequences
  { token-id: uint }
  { count: uint }
)

;; Athlete to principal mapping
(define-map athlete-principals
  { athlete-address: principal }
  { athlete-id: uint }
)

;; User collection stats
(define-map user-stats
  { user: principal }
  {
    owned-count: uint,
    minted-count: uint,
    total-spent: uint,
    total-earned: uint
  }
)

;; Public Functions

;; Register athlete
(define-public (register-athlete (athlete-name (string-ascii 100)) (sport (string-ascii 50)))
  (let
    (
      (athlete-id (var-get athlete-nonce))
    )
    (asserts! (is-none (map-get? athlete-principals { athlete-address: tx-sender })) err-already-exists)
    
    (map-set athletes
      { athlete-id: athlete-id }
      {
        athlete-address: tx-sender,
        athlete-name: athlete-name,
        sport: sport,
        verified: false,
        items-endorsed: u0,
        registered-at: stacks-block-height
      }
    )
    
    (map-set athlete-principals
      { athlete-address: tx-sender }
      { athlete-id: athlete-id }
    )
    
    (var-set athlete-nonce (+ athlete-id u1))
    (ok athlete-id)
  )
)

;; Mint sports memorabilia NFT
(define-public (mint-collectible
    (item-type uint)
    (sport (string-ascii 50))
    (item-name (string-ascii 100))
    (description (string-ascii 500))
    (year uint)
    (event (string-ascii 100))
    (certificate-hash (buff 32)))
  (let
    (
      (token-id (var-get token-nonce))
      (stats (default-to
        { owned-count: u0, minted-count: u0, total-spent: u0, total-earned: u0 }
        (map-get? user-stats { user: tx-sender })))
    )
    (asserts! (and (>= item-type type-jersey) (<= item-type type-digital)) err-invalid-params)
    (asserts! (> year u1800) err-invalid-params)
    
    ;; Create NFT
    (map-set token-owners
      { token-id: token-id }
      { owner: tx-sender }
    )
    
    ;; Set metadata
    (map-set collectibles
      { token-id: token-id }
      {
        item-type: item-type,
        sport: sport,
        item-name: item-name,
        description: description,
        year: year,
        event: event,
        certificate-hash: certificate-hash,
        verified: false,
        minted-at: stacks-block-height,
        minter: tx-sender
      }
    )
    
    ;; Initialize transfer sequence
    (map-set transfer-sequences
      { token-id: token-id }
      { count: u0 }
    )
    
    ;; Update user stats
    (map-set user-stats
      { user: tx-sender }
      {
        owned-count: (+ (get owned-count stats) u1),
        minted-count: (+ (get minted-count stats) u1),
        total-spent: (get total-spent stats),
        total-earned: (get total-earned stats)
      }
    )
    
    ;; Update counters
    (var-set token-nonce (+ token-id u1))
    (var-set total-minted (+ (var-get total-minted) u1))
    
    (ok token-id)
  )
)

;; Athlete endorses collectible
(define-public (endorse-collectible
    (token-id uint)
    (signature-hash (buff 32))
    (endorsement-note (string-ascii 200)))
  (let
    (
      (collectible (unwrap! (map-get? collectibles { token-id: token-id }) err-not-found))
      (athlete-info (unwrap! (map-get? athlete-principals { athlete-address: tx-sender }) err-not-athlete))
      (athlete-id (get athlete-id athlete-info))
      (athlete-data (unwrap! (map-get? athletes { athlete-id: athlete-id }) err-not-found))
    )
    (asserts! (is-none (map-get? endorsements { token-id: token-id, athlete-id: athlete-id })) err-already-verified)
    
    ;; Create endorsement
    (map-set endorsements
      { token-id: token-id, athlete-id: athlete-id }
      {
        signed: true,
        signature-hash: signature-hash,
        endorsed-at: stacks-block-height,
        endorsement-note: endorsement-note
      }
    )
    
    ;; Update athlete stats
    (map-set athletes
      { athlete-id: athlete-id }
      (merge athlete-data {
        items-endorsed: (+ (get items-endorsed athlete-data) u1)
      })
    )
    
    ;; Mark collectible as verified
    (map-set collectibles
      { token-id: token-id }
      (merge collectible { verified: true })
    )
    
    (var-set total-verified (+ (var-get total-verified) u1))
    (ok true)
  )
)

;; List collectible for sale
(define-public (list-for-sale (token-id uint) (price uint))
  (let
    (
      (owner-data (unwrap! (map-get? token-owners { token-id: token-id }) err-not-found))
    )
    (asserts! (is-eq (get owner owner-data) tx-sender) err-not-owner)
    (asserts! (> price u0) err-invalid-params)
    
    (map-set listings
      { token-id: token-id }
      {
        seller: tx-sender,
        price: price,
        listed-at: stacks-block-height,
        active: true
      }
    )
    
    (ok true)
  )
)

;; Buy listed collectible
(define-public (buy-collectible (token-id uint))
  (let
    (
      (listing (unwrap! (map-get? listings { token-id: token-id }) err-not-found))
      (owner-data (unwrap! (map-get? token-owners { token-id: token-id }) err-not-found))
      (seller (get seller listing))
      (price (get price listing))
      (sequence-data (unwrap! (map-get? transfer-sequences { token-id: token-id }) err-not-found))
      (buyer-stats (default-to
        { owned-count: u0, minted-count: u0, total-spent: u0, total-earned: u0 }
        (map-get? user-stats { user: tx-sender })))
      (seller-stats (default-to
        { owned-count: u0, minted-count: u0, total-spent: u0, total-earned: u0 }
        (map-get? user-stats { user: seller })))
    )
    (asserts! (get active listing) err-not-for-sale)
    (asserts! (is-eq (get owner owner-data) seller) err-unauthorized)
    
    ;; Transfer payment
    (try! (stx-transfer? price tx-sender seller))
    
    ;; Transfer ownership
    (map-set token-owners
      { token-id: token-id }
      { owner: tx-sender }
    )
    
    ;; Record provenance
    (map-set ownership-history
      { token-id: token-id, sequence: (get count sequence-data) }
      {
        previous-owner: seller,
        new-owner: tx-sender,
        transferred-at: stacks-block-height,
        price: price
      }
    )
    
    ;; Update sequence
    (map-set transfer-sequences
      { token-id: token-id }
      { count: (+ (get count sequence-data) u1) }
    )
    
    ;; Deactivate listing
    (map-set listings
      { token-id: token-id }
      (merge listing { active: false })
    )
    
    ;; Update buyer stats
    (map-set user-stats
      { user: tx-sender }
      {
        owned-count: (+ (get owned-count buyer-stats) u1),
        minted-count: (get minted-count buyer-stats),
        total-spent: (+ (get total-spent buyer-stats) price),
        total-earned: (get total-earned buyer-stats)
      }
    )
    
    ;; Update seller stats
    (map-set user-stats
      { user: seller }
      {
        owned-count: (- (get owned-count seller-stats) u1),
        minted-count: (get minted-count seller-stats),
        total-spent: (get total-spent seller-stats),
        total-earned: (+ (get total-earned seller-stats) price)
      }
    )
    
    (ok true)
  )
)

;; Transfer collectible
(define-public (transfer-collectible (token-id uint) (recipient principal))
  (let
    (
      (owner-data (unwrap! (map-get? token-owners { token-id: token-id }) err-not-found))
      (sequence-data (unwrap! (map-get? transfer-sequences { token-id: token-id }) err-not-found))
    )
    (asserts! (is-eq (get owner owner-data) tx-sender) err-not-owner)
    
    ;; Transfer ownership
    (map-set token-owners
      { token-id: token-id }
      { owner: recipient }
    )
    
    ;; Record provenance
    (map-set ownership-history
      { token-id: token-id, sequence: (get count sequence-data) }
      {
        previous-owner: tx-sender,
        new-owner: recipient,
        transferred-at: stacks-block-height,
        price: u0
      }
    )
    
    ;; Update sequence
    (map-set transfer-sequences
      { token-id: token-id }
      { count: (+ (get count sequence-data) u1) }
    )
    
    (ok true)
  )
)

;; Fractionalize collectible
(define-public (fractionalize-collectible (token-id uint) (total-shares uint) (share-price uint))
  (let
    (
      (owner-data (unwrap! (map-get? token-owners { token-id: token-id }) err-not-found))
    )
    (asserts! (is-eq (get owner owner-data) tx-sender) err-not-owner)
    (asserts! (> total-shares u1) err-invalid-params)
    (asserts! (> share-price u0) err-invalid-params)
    
    (map-set fractional-collectibles
      { token-id: token-id }
      {
        total-shares: total-shares,
        available-shares: total-shares,
        share-price: share-price,
        is-fractionalized: true
      }
    )
    
    (ok true)
  )
)

;; Buy fractional share
(define-public (buy-fractional-share (token-id uint) (shares uint))
  (let
    (
      (fractional-info (unwrap! (map-get? fractional-collectibles { token-id: token-id }) err-not-found))
      (owner-data (unwrap! (map-get? token-owners { token-id: token-id }) err-not-found))
      (existing-shares (default-to
        { shares: u0, acquired-at: u0 }
        (map-get? fractional-shares { token-id: token-id, owner: tx-sender })))
      (total-cost (* shares (get share-price fractional-info)))
    )
    (asserts! (get is-fractionalized fractional-info) err-invalid-params)
    (asserts! (<= shares (get available-shares fractional-info)) err-insufficient-payment)
    
    ;; Transfer payment to owner
    (try! (stx-transfer? total-cost tx-sender (get owner owner-data)))
    
    ;; Update fractional ownership
    (map-set fractional-shares
      { token-id: token-id, owner: tx-sender }
      {
        shares: (+ (get shares existing-shares) shares),
        acquired-at: stacks-block-height
      }
    )
    
    ;; Update available shares
    (map-set fractional-collectibles
      { token-id: token-id }
      (merge fractional-info {
        available-shares: (- (get available-shares fractional-info) shares)
      })
    )
    
    (ok true)
  )
)

;; Read-only functions

;; Get token owner
(define-read-only (get-owner (token-id uint))
  (map-get? token-owners { token-id: token-id })
)

;; Get collectible metadata
(define-read-only (get-collectible (token-id uint))
  (map-get? collectibles { token-id: token-id })
)

;; Get athlete info
(define-read-only (get-athlete (athlete-id uint))
  (map-get? athletes { athlete-id: athlete-id })
)

;; Get endorsement
(define-read-only (get-endorsement (token-id uint) (athlete-id uint))
  (map-get? endorsements { token-id: token-id, athlete-id: athlete-id })
)

;; Get listing
(define-read-only (get-listing (token-id uint))
  (map-get? listings { token-id: token-id })
)

;; Get fractional info
(define-read-only (get-fractional-info (token-id uint))
  (map-get? fractional-collectibles { token-id: token-id })
)

;; Get user's fractional shares
(define-read-only (get-fractional-shares (token-id uint) (owner principal))
  (map-get? fractional-shares { token-id: token-id, owner: owner })
)

;; Get ownership history
(define-read-only (get-provenance (token-id uint) (sequence uint))
  (map-get? ownership-history { token-id: token-id, sequence: sequence })
)

;; Get user stats
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Get total minted
(define-read-only (get-total-minted)
  (ok (var-get total-minted))
)

;; Get total verified
(define-read-only (get-total-verified)
  (ok (var-get total-verified))
)

;; Get token URI
(define-read-only (get-token-uri (token-id uint))
  (ok (some uri-base))
)
