(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-permit-expired (err u105))
(define-constant err-not-renewable (err u106))
(define-constant permit-fee u1000000)

(define-non-fungible-token permit uint)

(define-map permits
    uint
    {
        owner: principal,
        property-id: (string-ascii 34),
        zoning-type: (string-ascii 10),
        status: (string-ascii 10),
        inspector: (optional principal),
        approved-at: (optional uint),
        expires-at: (optional uint),
        renewed-count: uint,
        metadata-uri: (string-ascii 256),
        violation-count: uint
    }
)

(define-map inspectors principal bool)

(define-map property-permits
    (string-ascii 34)
    (list 10 uint)
)

(define-data-var permit-counter uint u0)

(define-map owner-permits principal (list 100 uint))

(define-map appeals
    uint
    {
        reason: (string-ascii 256),
        status: (string-ascii 10),
        appealed-at: uint
    }
)



(define-public (register-inspector (inspector principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set inspectors inspector true))
    )
)

(define-public (remove-inspector (inspector principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete inspectors inspector))
    )
)

(define-read-only (is-inspector (address principal))
    (default-to false (map-get? inspectors address))
)

(define-public (submit-permit-application 
    (property-id (string-ascii 34))
    (zoning-type (string-ascii 10))
    (metadata-uri (string-ascii 256)))
    (let
        ((permit-id (+ (var-get permit-counter) u1))
         (property-permits-list (default-to (list) (map-get? property-permits property-id))))
        (asserts! (< (len property-permits-list) u10) err-already-exists)
        (try! (nft-mint? permit permit-id tx-sender))
        (map-set permits permit-id {
            owner: tx-sender,
            property-id: property-id,
            zoning-type: zoning-type,
            status: "pending",
            inspector: none,
            approved-at: none,
            expires-at: none,
            renewed-count: u0,
            metadata-uri: metadata-uri,
            violation-count: u0
        })

        (map-set property-permits property-id (unwrap! (as-max-len? (append property-permits-list permit-id) u10) err-already-exists))
        (var-set permit-counter permit-id)
        (ok permit-id)
    )
)

(define-public (approve-permit (permit-id uint))
    (let ((permit-data (unwrap! (map-get? permits permit-id) err-not-found)))
        (asserts! (is-inspector tx-sender) err-unauthorized)
        (asserts! (is-eq (get status permit-data) "pending") err-invalid-status)
        (ok (map-set permits permit-id 
            (merge permit-data {
                status: "approved",
                inspector: (some tx-sender),
                approved-at: (some burn-block-height),
                expires-at: (some (+ burn-block-height u8760))
            })
        ))
    )
)

(define-public (reject-permit (permit-id uint))
    (let ((permit-data (unwrap! (map-get? permits permit-id) err-not-found)))
        (asserts! (is-inspector tx-sender) err-unauthorized)
        (asserts! (is-eq (get status permit-data) "pending") err-invalid-status)
        (ok (map-set permits permit-id 
            (merge permit-data {
                status: "rejected",
                inspector: (some tx-sender),
                approved-at: none
            })
        ))
    )
)

(define-public (transfer-permit (permit-id uint) (recipient principal))
    (let ((permit-data (unwrap! (map-get? permits permit-id) err-not-found)))
        (asserts! (is-eq (get owner permit-data) tx-sender) err-unauthorized)
        (try! (nft-transfer? permit permit-id tx-sender recipient))
        (ok (map-set permits permit-id
            (merge permit-data {
                owner: recipient
            })
        ))
    )
)

(define-read-only (get-permit (permit-id uint))
    (map-get? permits permit-id)
)

(define-read-only (get-property-permits (property-id (string-ascii 34)))
    (map-get? property-permits property-id)
)

(define-public (renew-permit (permit-id uint) (extension-blocks uint))
    (let ((permit-data (unwrap! (map-get? permits permit-id) err-not-found)))
        (asserts! (is-eq (get owner permit-data) tx-sender) err-unauthorized)
        (asserts! (is-eq (get status permit-data) "approved") err-not-renewable)
        (asserts! (> extension-blocks u0) err-invalid-status)
        (asserts! (<= extension-blocks u17520) err-invalid-status)
        (let ((current-expiry (default-to burn-block-height (get expires-at permit-data)))
              (new-expiry (+ current-expiry extension-blocks))
              (current-renewed-count (get renewed-count permit-data)))
            (asserts! (< current-renewed-count u5) err-not-renewable)
            (ok (map-set permits permit-id 
                (merge permit-data {
                    expires-at: (some new-expiry),
                    renewed-count: (+ current-renewed-count u1)
                })
            ))
        )
    )
)

(define-read-only (is-permit-expired (permit-id uint))
    (match (map-get? permits permit-id)
        permit-data 
        (match (get expires-at permit-data)
            expiry-block (> burn-block-height expiry-block)
            false
        )
        false
    )
)

(define-read-only (get-permit-expiry (permit-id uint))
    (match (map-get? permits permit-id)
        permit-data (get expires-at permit-data)
        none
    )
)

(define-read-only (get-renewal-count (permit-id uint))
    (match (map-get? permits permit-id)
        permit-data (some (get renewed-count permit-data))
        none
    )
)
(define-public (revoke-permit (permit-id uint))
    (let ((permit-data (unwrap! (map-get? permits permit-id) err-not-found)))
        (asserts! (is-inspector tx-sender) err-unauthorized)
        (asserts! (is-eq (get status permit-data) "approved") err-invalid-status)
        (ok (map-set permits permit-id 
            (merge permit-data {
                status: "revoked",
                inspector: (some tx-sender),
                approved-at: none,
                expires-at: none
            })
        ))
    )
)
(define-public (report-violation (permit-id uint))
    (let ((permit-data (unwrap! (map-get? permits permit-id) err-not-found)))
        (asserts! (is-inspector tx-sender) err-unauthorized)
        (asserts! (is-eq (get status permit-data) "approved") err-invalid-status)
        (ok (map-set permits permit-id
            (merge permit-data {
                violation-count: (+ (get violation-count permit-data) u1)
            })
        ))
    )
)
(define-read-only (get-violation-count (permit-id uint))
     (match (map-get? permits permit-id)
         permit-data (some (get violation-count permit-data))
         none
     )
 )

(define-public (submit-permit-application-with-fee
     (property-id (string-ascii 34))
     (zoning-type (string-ascii 10))
     (metadata-uri (string-ascii 256)))
     (let
         ((permit-id (+ (var-get permit-counter) u1))
          (property-permits-list (default-to (list) (map-get? property-permits property-id))))
         (asserts! (< (len property-permits-list) u10) err-already-exists)
         (try! (stx-transfer? permit-fee tx-sender contract-owner))
         (try! (nft-mint? permit permit-id tx-sender))
         (map-set permits permit-id {
             owner: tx-sender,
             property-id: property-id,
             zoning-type: zoning-type,
             status: "pending",
             inspector: none,
             approved-at: none,
             expires-at: none,
             renewed-count: u0,
             metadata-uri: metadata-uri,
             violation-count: u0
         })
         (map-set property-permits property-id (unwrap! (as-max-len? (append property-permits-list permit-id) u10) err-already-exists))
         (var-set permit-counter permit-id)
         (ok permit-id)
     )
 )

(define-public (submit-appeal (permit-id uint) (reason (string-ascii 256)))
   (let ((permit-data (unwrap! (map-get? permits permit-id) err-not-found)))
       (asserts! (is-eq (get owner permit-data) tx-sender) err-unauthorized)
       (asserts! (or (is-eq (get status permit-data) "rejected") (is-eq (get status permit-data) "revoked")) err-invalid-status)
       (asserts! (is-none (map-get? appeals permit-id)) err-already-exists)
       (ok (map-set appeals permit-id {
           reason: reason,
           status: "pending",
           appealed-at: burn-block-height
       }))
   )
)

(define-public (approve-appeal (permit-id uint))
   (let ((permit-data (unwrap! (map-get? permits permit-id) err-not-found))
         (appeal-data (unwrap! (map-get? appeals permit-id) err-not-found)))
       (asserts! (is-inspector tx-sender) err-unauthorized)
       (asserts! (is-eq (get status appeal-data) "pending") err-invalid-status)
       (map-delete appeals permit-id)
       (ok (map-set permits permit-id
           (merge permit-data {
               status: "approved",
               inspector: (some tx-sender),
               approved-at: (some burn-block-height),
               expires-at: (some (+ burn-block-height u8760))
           })
       ))
   )
)

(define-public (reject-appeal (permit-id uint))
   (let ((appeal-data (unwrap! (map-get? appeals permit-id) err-not-found)))
       (asserts! (is-inspector tx-sender) err-unauthorized)
       (asserts! (is-eq (get status appeal-data) "pending") err-invalid-status)
       (ok (map-set appeals permit-id
           (merge appeal-data {
               status: "rejected"
           })
       ))
   )
)

(define-read-only (get-appeal (permit-id uint))
   (map-get? appeals permit-id)
)