;; title: Blockchain-Credential-Vault
;; version: 1.0.0
;; summary: Tamper-proof credential verification system for educational institutions
;; description: A decentralized system for issuing and verifying certificates, transcripts, and professional licenses

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-credential (err u104))
(define-constant err-credential-revoked (err u105))
(define-constant err-institution-not-authorized (err u106))
(define-constant err-share-not-found (err u107))
(define-constant err-share-expired (err u108))
(define-constant err-not-credential-owner (err u109))

(define-data-var next-credential-id uint u1)
(define-data-var next-institution-id uint u1)

(define-map institutions
  { institution-id: uint }
  {
    name: (string-ascii 100),
    principal: principal,
    authorized: bool,
    created-at: uint
  }
)

(define-map institution-principals
  { principal: principal }
  { institution-id: uint }
)

(define-map credentials
  { credential-id: uint }
  {
    recipient: principal,
    institution-id: uint,
    credential-type: (string-ascii 50),
    credential-hash: (buff 32),
    metadata: (string-ascii 500),
    issued-at: uint,
    revoked: bool,
    revoked-at: (optional uint)
  }
)

(define-map recipient-credentials
  { recipient: principal, index: uint }
  { credential-id: uint }
)

(define-map recipient-credential-count
  { recipient: principal }
  { count: uint }
)

(define-map credential-shares
  { credential-id: uint, viewer: principal }
  {
    granted-by: principal,
    expires-at: uint,
    revoked: bool
  }
)

(define-public (register-institution (name (string-ascii 100)) (institution-principal principal))
  (let
    (
      (institution-id (var-get next-institution-id))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? institution-principals { principal: institution-principal })) err-already-exists)
    (map-set institutions
      { institution-id: institution-id }
      {
        name: name,
        principal: institution-principal,
        authorized: true,
        created-at: stacks-block-height
      }
    )
    (map-set institution-principals
      { principal: institution-principal }
      { institution-id: institution-id }
    )
    (var-set next-institution-id (+ institution-id u1))
    (ok institution-id)
  )
)

(define-public (authorize-institution (institution-id uint) (authorized bool))
  (let
    (
      (institution (unwrap! (map-get? institutions { institution-id: institution-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set institutions
      { institution-id: institution-id }
      (merge institution { authorized: authorized })
    )
    (ok true)
  )
)

(define-public (issue-credential 
  (recipient principal)
  (credential-type (string-ascii 50))
  (credential-hash (buff 32))
  (metadata (string-ascii 500)))
  (let
    (
      (institution-data (unwrap! (map-get? institution-principals { principal: tx-sender }) err-unauthorized))
      (institution (unwrap! (map-get? institutions { institution-id: (get institution-id institution-data) }) err-not-found))
      (credential-id (var-get next-credential-id))
      (current-count (default-to u0 (get count (map-get? recipient-credential-count { recipient: recipient }))))
    )
    (asserts! (get authorized institution) err-institution-not-authorized)
    (map-set credentials
      { credential-id: credential-id }
      {
        recipient: recipient,
        institution-id: (get institution-id institution-data),
        credential-type: credential-type,
        credential-hash: credential-hash,
        metadata: metadata,
        issued-at: stacks-block-height,
        revoked: false,
        revoked-at: none
      }
    )
    (map-set recipient-credentials
      { recipient: recipient, index: current-count }
      { credential-id: credential-id }
    )
    (map-set recipient-credential-count
      { recipient: recipient }
      { count: (+ current-count u1) }
    )
    (var-set next-credential-id (+ credential-id u1))
    (ok credential-id)
  )
)

(define-public (revoke-credential (credential-id uint))
  (let
    (
      (credential (unwrap! (map-get? credentials { credential-id: credential-id }) err-not-found))
      (institution-data (unwrap! (map-get? institution-principals { principal: tx-sender }) err-unauthorized))
    )
    (asserts! (is-eq (get institution-id credential) (get institution-id institution-data)) err-unauthorized)
    (asserts! (not (get revoked credential)) err-credential-revoked)
    (map-set credentials
      { credential-id: credential-id }
      (merge credential {
        revoked: true,
        revoked-at: (some stacks-block-height)
      })
    )
    (ok true)
  )
)

(define-public (verify-credential-hash (credential-id uint) (provided-hash (buff 32)))
  (let
    (
      (credential (unwrap! (map-get? credentials { credential-id: credential-id }) err-not-found))
    )
    (asserts! (not (get revoked credential)) err-credential-revoked)
    (ok (is-eq (get credential-hash credential) provided-hash))
  )
)

(define-read-only (get-credential (credential-id uint))
  (map-get? credentials { credential-id: credential-id })
)

(define-read-only (get-institution (institution-id uint))
  (map-get? institutions { institution-id: institution-id })
)

(define-read-only (get-institution-by-principal (institution-principal principal))
  (match (map-get? institution-principals { principal: institution-principal })
    institution-data (map-get? institutions { institution-id: (get institution-id institution-data) })
    none
  )
)

(define-read-only (get-recipient-credential-count (recipient principal))
  (default-to u0 (get count (map-get? recipient-credential-count { recipient: recipient })))
)

(define-read-only (get-recipient-credential-by-index (recipient principal) (index uint))
  (match (map-get? recipient-credentials { recipient: recipient, index: index })
    credential-ref (map-get? credentials { credential-id: (get credential-id credential-ref) })
    none
  )
)

(define-read-only (is-credential-valid (credential-id uint))
  (match (map-get? credentials { credential-id: credential-id })
    credential (and (not (get revoked credential)) true)
    false
  )
)

(define-read-only (get-credential-with-institution (credential-id uint))
  (match (map-get? credentials { credential-id: credential-id })
    credential 
    (let
      (
        (institution (map-get? institutions { institution-id: (get institution-id credential) }))
      )
      (some {
        credential: credential,
        institution: institution
      })
    )
    none
  )
)

(define-read-only (verify-credential-authenticity (credential-id uint) (expected-recipient principal) (expected-type (string-ascii 50)))
  (match (map-get? credentials { credential-id: credential-id })
    credential
    (and 
      (is-eq (get recipient credential) expected-recipient)
      (is-eq (get credential-type credential) expected-type)
      (not (get revoked credential))
    )
    false
  )
)

(define-read-only (get-total-credentials)
  (- (var-get next-credential-id) u1)
)

(define-read-only (get-total-institutions)
  (- (var-get next-institution-id) u1)
)

(define-public (share-credential (credential-id uint) (viewer principal) (duration-blocks uint))
  (let
    (
      (credential (unwrap! (map-get? credentials { credential-id: credential-id }) err-not-found))
      (expires-at (+ stacks-block-height duration-blocks))
    )
    (asserts! (is-eq tx-sender (get recipient credential)) err-not-credential-owner)
    (asserts! (not (get revoked credential)) err-credential-revoked)
    (map-set credential-shares
      { credential-id: credential-id, viewer: viewer }
      {
        granted-by: tx-sender,
        expires-at: expires-at,
        revoked: false
      }
    )
    (ok expires-at)
  )
)

(define-public (revoke-share (credential-id uint) (viewer principal))
  (let
    (
      (credential (unwrap! (map-get? credentials { credential-id: credential-id }) err-not-found))
      (share (unwrap! (map-get? credential-shares { credential-id: credential-id, viewer: viewer }) err-share-not-found))
    )
    (asserts! (is-eq tx-sender (get recipient credential)) err-not-credential-owner)
    (map-set credential-shares
      { credential-id: credential-id, viewer: viewer }
      (merge share { revoked: true })
    )
    (ok true)
  )
)

(define-read-only (get-shared-credential (credential-id uint))
  (let
    (
      (credential (unwrap! (map-get? credentials { credential-id: credential-id }) err-not-found))
      (share (unwrap! (map-get? credential-shares { credential-id: credential-id, viewer: tx-sender }) err-share-not-found))
    )
    (asserts! (not (get revoked share)) err-share-not-found)
    (asserts! (<= stacks-block-height (get expires-at share)) err-share-expired)
    (ok credential)
  )
)

(define-read-only (check-share-status (credential-id uint) (viewer principal))
  (match (map-get? credential-shares { credential-id: credential-id, viewer: viewer })
    share
    (some {
      active: (and (not (get revoked share)) (<= stacks-block-height (get expires-at share))),
      expires-at: (get expires-at share),
      revoked: (get revoked share)
    })
    none
  )
)
