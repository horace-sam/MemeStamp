;; title: MemeStamp
;; version: 1.0.0
;; summary: Protocol for minting internet meme creation timestamps and viral content ownership claims
;; description: Allows users to register memes with timestamps, claim ownership, and track viral content on the Stacks blockchain

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; data vars
;;
(define-data-var meme-nonce uint u0)

;; data maps
;;

;; Map to store meme metadata
(define-map memes
    { meme-id: uint }
    {
        creator: principal,
        content-hash: (string-ascii 64),
        title: (string-utf8 100),
        timestamp: uint,
        viral-score: uint
    }
)

;; Map to track content hash to prevent duplicates
(define-map content-registry
    { content-hash: (string-ascii 64) }
    { meme-id: uint }
)

;; Map to track user's meme count
(define-map user-memes
    { user: principal }
    { meme-count: uint }
)

;; Map to track viral endorsements (likes/upvotes)
(define-map viral-endorsements
    { meme-id: uint, endorser: principal }
    { endorsed: bool }
)

;; public functions
;;

;; Mint a new meme timestamp claim
(define-public (mint-meme (content-hash (string-ascii 64)) (title (string-utf8 100)))
    (let
        (
            (meme-id (+ (var-get meme-nonce) u1))
            (creator tx-sender)
        )
        ;; Check if content hash is not empty
        (asserts! (> (len content-hash) u0) err-invalid-input)
        (asserts! (> (len title) u0) err-invalid-input)

        ;; Check if content already exists
        (asserts! (is-none (map-get? content-registry { content-hash: content-hash })) err-already-exists)

        ;; Create meme record
        (map-set memes
            { meme-id: meme-id }
            {
                creator: creator,
                content-hash: content-hash,
                title: title,
                timestamp: stacks-block-height,
                viral-score: u0
            }
        )

        ;; Register content hash
        (map-set content-registry
            { content-hash: content-hash }
            { meme-id: meme-id }
        )

        ;; Update user meme count
        (map-set user-memes
            { user: creator }
            { meme-count: (+ (get-user-meme-count creator) u1) }
        )

        ;; Increment nonce
        (var-set meme-nonce meme-id)

        (ok meme-id)
    )
)

;; Endorse a meme to increase its viral score
(define-public (endorse-meme (meme-id uint))
    (let
        (
            (meme (unwrap! (map-get? memes { meme-id: meme-id }) err-not-found))
            (endorser tx-sender)
            (current-endorsement (map-get? viral-endorsements { meme-id: meme-id, endorser: endorser }))
        )
        ;; Check if already endorsed
        (asserts! (is-none current-endorsement) err-already-exists)

        ;; Record endorsement
        (map-set viral-endorsements
            { meme-id: meme-id, endorser: endorser }
            { endorsed: true }
        )

        ;; Increment viral score
        (map-set memes
            { meme-id: meme-id }
            (merge meme { viral-score: (+ (get viral-score meme) u1) })
        )

        (ok true)
    )
)

;; Remove endorsement from a meme
(define-public (remove-endorsement (meme-id uint))
    (let
        (
            (meme (unwrap! (map-get? memes { meme-id: meme-id }) err-not-found))
            (endorser tx-sender)
            (current-endorsement (unwrap! (map-get? viral-endorsements { meme-id: meme-id, endorser: endorser }) err-not-found))
        )
        ;; Delete endorsement
        (map-delete viral-endorsements { meme-id: meme-id, endorser: endorser })

        ;; Decrement viral score
        (map-set memes
            { meme-id: meme-id }
            (merge meme { viral-score: (if (> (get viral-score meme) u0) (- (get viral-score meme) u1) u0) })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get meme details by ID
(define-read-only (get-meme (meme-id uint))
    (map-get? memes { meme-id: meme-id })
)

;; Get meme ID by content hash
(define-read-only (get-meme-by-hash (content-hash (string-ascii 64)))
    (map-get? content-registry { content-hash: content-hash })
)

;; Check if user endorsed a meme
(define-read-only (has-endorsed (meme-id uint) (user principal))
    (is-some (map-get? viral-endorsements { meme-id: meme-id, endorser: user }))
)

;; Get total meme count
(define-read-only (get-total-memes)
    (ok (var-get meme-nonce))
)

;; Get user's meme count
(define-read-only (get-user-meme-count (user principal))
    (default-to u0 (get meme-count (map-get? user-memes { user: user })))
)

;; Verify ownership of a meme
(define-read-only (verify-ownership (meme-id uint) (user principal))
    (match (map-get? memes { meme-id: meme-id })
        meme (ok (is-eq (get creator meme) user))
        (ok false)
    )
)

;; Get meme viral score
(define-read-only (get-viral-score (meme-id uint))
    (match (map-get? memes { meme-id: meme-id })
        meme (ok (get viral-score meme))
        err-not-found
    )
)

;; private functions
;;
