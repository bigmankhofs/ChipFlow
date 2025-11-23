;; ChipFlow - Electronic Component Traceability Protocol
;; A protocol that tokenizes electronic component data, proving on-chain authenticity and origin against counterfeit threats.

;; token definitions
(define-non-fungible-token chip-component uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-not-authorized (err u104))
(define-constant err-invalid-manufacturer (err u105))

;; data vars
(define-data-var last-token-id uint u0)

;; data maps
;; Store manufacturer information
(define-map authorized-manufacturers principal bool)

;; Store component metadata
(define-map component-data
  uint
  {
    manufacturer: principal,
    component-type: (string-ascii 50),
    serial-number: (string-ascii 100),
    manufacture-date: uint,
    origin-country: (string-ascii 50),
    batch-number: (string-ascii 50),
    verified: bool
  }
)

;; Store chain of custody transfers
(define-map custody-chain
  {token-id: uint, transfer-index: uint}
  {
    from: principal,
    to: principal,
    transfer-date: uint,
    notes: (string-ascii 200)
  }
)

;; Track number of transfers per token
(define-map transfer-count uint uint)

;; public functions

;; Initialize contract by adding contract owner as authorized manufacturer
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-manufacturers contract-owner true))
  )
)

;; Add authorized manufacturer (only contract owner)
(define-public (add-manufacturer (manufacturer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-manufacturers manufacturer true))
  )
)

;; Remove authorized manufacturer (only contract owner)
(define-public (remove-manufacturer (manufacturer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete authorized-manufacturers manufacturer))
  )
)

;; Mint a new component token (only authorized manufacturers)
(define-public (mint-component
  (recipient principal)
  (component-type (string-ascii 50))
  (serial-number (string-ascii 100))
  (manufacture-date uint)
  (origin-country (string-ascii 50))
  (batch-number (string-ascii 50))
)
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
      (is-authorized (default-to false (map-get? authorized-manufacturers tx-sender)))
    )
    (asserts! is-authorized err-not-authorized)
    (try! (nft-mint? chip-component token-id recipient))
    (map-set component-data token-id {
      manufacturer: tx-sender,
      component-type: component-type,
      serial-number: serial-number,
      manufacture-date: manufacture-date,
      origin-country: origin-country,
      batch-number: batch-number,
      verified: true
    })
    (map-set transfer-count token-id u0)
    (var-set last-token-id token-id)
    (ok token-id)
  )
)

;; Transfer component with custody tracking
(define-public (transfer-component (token-id uint) (sender principal) (recipient principal) (notes (string-ascii 200)))
  (let
    (
      (current-owner (unwrap! (nft-get-owner? chip-component token-id) err-token-not-found))
      (current-count (default-to u0 (map-get? transfer-count token-id)))
    )
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (asserts! (is-eq sender current-owner) err-not-token-owner)
    (try! (nft-transfer? chip-component token-id sender recipient))
    (map-set custody-chain
      {token-id: token-id, transfer-index: current-count}
      {
        from: sender,
        to: recipient,
        transfer-date: stacks-block-height,
        notes: notes
      }
    )
    (map-set transfer-count token-id (+ current-count u1))
    (ok true)
  )
)

;; Verify component authenticity (only contract owner or manufacturer)
(define-public (verify-component (token-id uint))
  (let
    (
      (component (unwrap! (map-get? component-data token-id) err-token-not-found))
      (is-manufacturer (is-eq tx-sender (get manufacturer component)))
      (is-owner (is-eq tx-sender contract-owner))
    )
    (asserts! (or is-manufacturer is-owner) err-not-authorized)
    (ok (map-set component-data token-id (merge component {verified: true})))
  )
)

;; Flag component as potentially counterfeit
(define-public (flag-component (token-id uint))
  (let
    (
      (component (unwrap! (map-get? component-data token-id) err-token-not-found))
      (is-manufacturer (is-eq tx-sender (get manufacturer component)))
      (is-owner (is-eq tx-sender contract-owner))
    )
    (asserts! (or is-manufacturer is-owner) err-not-authorized)
    (ok (map-set component-data token-id (merge component {verified: false})))
  )
)

;; read only functions

;; Get component data
(define-read-only (get-component-data (token-id uint))
  (map-get? component-data token-id)
)

;; Get custody chain entry
(define-read-only (get-custody-record (token-id uint) (transfer-index uint))
  (map-get? custody-chain {token-id: token-id, transfer-index: transfer-index})
)

;; Get total transfers for a component
(define-read-only (get-transfer-count (token-id uint))
  (default-to u0 (map-get? transfer-count token-id))
)

;; Check if manufacturer is authorized
(define-read-only (is-authorized-manufacturer (manufacturer principal))
  (default-to false (map-get? authorized-manufacturers manufacturer))
)

;; Get last token ID
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Get component owner
(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? chip-component token-id))
)

;; Get token URI (optional metadata)
(define-read-only (get-token-uri (token-id uint))
  (ok none)
)

;; Simple transfer function (use transfer-component for custody tracking)
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (nft-transfer? chip-component token-id sender recipient)
  )
)
