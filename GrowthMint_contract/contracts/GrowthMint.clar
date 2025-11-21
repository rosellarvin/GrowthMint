;; title: GrowthMint
;; version: 1.0.0
;; summary: Food innovation protocol minting synthetic tokens
;; description: Track vertical farming, lab-grown meat, cellular agriculture, and food tech breakthroughs

;; traits
;; Implements SIP-010 Fungible Token Standard
;; Note: trait implementation commented out for local development
;; (impl-trait 'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE.sip-010-trait-ft-standard.sip-010-trait)

;; token definitions
(define-fungible-token growth-token)

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_CATEGORY (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_NOT_FOUND (err u103))
(define-constant ERR_INVALID_AMOUNT (err u104))
(define-constant ERR_INSUFFICIENT_BALANCE (err u105))

;; Innovation category constants
(define-constant CATEGORY_VERTICAL_FARMING u1)
(define-constant CATEGORY_LAB_GROWN_MEAT u2)
(define-constant CATEGORY_CELLULAR_AGRICULTURE u3)
(define-constant CATEGORY_FOOD_TECH u4)

;; Token metadata
(define-constant TOKEN_NAME "GrowthMint Token")
(define-constant TOKEN_SYMBOL "GRWT")
(define-constant TOKEN_DECIMALS u6)

;; data vars
(define-data-var contract-uri (optional (string-utf8 256)) (some u"https://growthmint.io/metadata"))
(define-data-var total-innovations uint u0)
(define-data-var token-supply uint u0)

;; data maps
;; Track authorized minters
(define-map authorized-minters principal bool)

;; Track innovation breakthroughs
(define-map innovations
    uint ;; innovation-id
    {
        category: uint,
        name: (string-utf8 256),
        tokens-minted: uint,
        creator: principal,
        timestamp: uint
    }
)

;; Track tokens minted per category
(define-map category-totals uint uint)

;; Track user contributions per category
(define-map user-category-contributions
    { user: principal, category: uint }
    uint
)

;; public functions

;; SIP-010 Standard Functions

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) ERR_UNAUTHORIZED)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (try! (ft-transfer? growth-token amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

(define-read-only (get-name)
    (ok TOKEN_NAME)
)

(define-read-only (get-symbol)
    (ok TOKEN_SYMBOL)
)

(define-read-only (get-decimals)
    (ok TOKEN_DECIMALS)
)

(define-read-only (get-balance (account principal))
    (ok (ft-get-balance growth-token account))
)

(define-read-only (get-total-supply)
    (ok (var-get token-supply))
)

(define-read-only (get-token-uri)
    (ok (var-get contract-uri))
)

;; Authorization Management

(define-public (set-authorized-minter (minter principal) (authorized bool))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (ok (map-set authorized-minters minter authorized))
    )
)

(define-read-only (is-authorized-minter (minter principal))
    (default-to false (map-get? authorized-minters minter))
)

;; Innovation Registration and Token Minting

(define-public (register-innovation (category uint) (name (string-utf8 256)) (token-amount uint))
    (let
        (
            (innovation-id (+ (var-get total-innovations) u1))
            (current-block-height stacks-block-height)
        )
        (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-authorized-minter tx-sender)) ERR_UNAUTHORIZED)
        (asserts! (is-valid-category category) ERR_INVALID_CATEGORY)
        (asserts! (> token-amount u0) ERR_INVALID_AMOUNT)

        ;; Register the innovation
        (map-set innovations innovation-id {
            category: category,
            name: name,
            tokens-minted: token-amount,
            creator: tx-sender,
            timestamp: current-block-height
        })

        ;; Update category totals
        (map-set category-totals category
            (+ (get-category-total category) token-amount))

        ;; Update user category contributions
        (map-set user-category-contributions
            { user: tx-sender, category: category }
            (+ (get-user-category-contribution tx-sender category) token-amount))

        ;; Mint tokens to the creator
        (try! (ft-mint? growth-token token-amount tx-sender))

        ;; Update totals
        (var-set total-innovations innovation-id)
        (var-set token-supply (+ (var-get token-supply) token-amount))

        (print {
            event: "innovation-registered",
            innovation-id: innovation-id,
            category: category,
            name: name,
            tokens-minted: token-amount,
            creator: tx-sender
        })

        (ok innovation-id)
    )
)

(define-public (mint-to-recipient (recipient principal) (category uint) (name (string-utf8 256)) (token-amount uint))
    (let
        (
            (innovation-id (+ (var-get total-innovations) u1))
            (current-block-height stacks-block-height)
        )
        (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-authorized-minter tx-sender)) ERR_UNAUTHORIZED)
        (asserts! (is-valid-category category) ERR_INVALID_CATEGORY)
        (asserts! (> token-amount u0) ERR_INVALID_AMOUNT)

        ;; Register the innovation
        (map-set innovations innovation-id {
            category: category,
            name: name,
            tokens-minted: token-amount,
            creator: recipient,
            timestamp: current-block-height
        })

        ;; Update category totals
        (map-set category-totals category
            (+ (get-category-total category) token-amount))

        ;; Update user category contributions
        (map-set user-category-contributions
            { user: recipient, category: category }
            (+ (get-user-category-contribution recipient category) token-amount))

        ;; Mint tokens to the recipient
        (try! (ft-mint? growth-token token-amount recipient))

        ;; Update totals
        (var-set total-innovations innovation-id)
        (var-set token-supply (+ (var-get token-supply) token-amount))

        (print {
            event: "innovation-registered",
            innovation-id: innovation-id,
            category: category,
            name: name,
            tokens-minted: token-amount,
            recipient: recipient,
            minter: tx-sender
        })

        (ok innovation-id)
    )
)

;; Burn tokens
(define-public (burn (amount uint))
    (begin
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (try! (ft-burn? growth-token amount tx-sender))
        (var-set token-supply (- (var-get token-supply) amount))
        (print {
            event: "tokens-burned",
            amount: amount,
            burner: tx-sender
        })
        (ok true)
    )
)

;; Update contract URI
(define-public (set-token-uri (new-uri (optional (string-utf8 256))))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (ok (var-set contract-uri new-uri))
    )
)

;; read only functions

(define-read-only (get-innovation (innovation-id uint))
    (map-get? innovations innovation-id)
)

(define-read-only (get-total-innovations)
    (var-get total-innovations)
)

(define-read-only (get-category-total (category uint))
    (default-to u0 (map-get? category-totals category))
)

(define-read-only (get-user-category-contribution (user principal) (category uint))
    (default-to u0 (map-get? user-category-contributions { user: user, category: category }))
)

(define-read-only (get-all-category-totals)
    (ok {
        vertical-farming: (get-category-total CATEGORY_VERTICAL_FARMING),
        lab-grown-meat: (get-category-total CATEGORY_LAB_GROWN_MEAT),
        cellular-agriculture: (get-category-total CATEGORY_CELLULAR_AGRICULTURE),
        food-tech: (get-category-total CATEGORY_FOOD_TECH)
    })
)

(define-read-only (get-user-all-contributions (user principal))
    (ok {
        vertical-farming: (get-user-category-contribution user CATEGORY_VERTICAL_FARMING),
        lab-grown-meat: (get-user-category-contribution user CATEGORY_LAB_GROWN_MEAT),
        cellular-agriculture: (get-user-category-contribution user CATEGORY_CELLULAR_AGRICULTURE),
        food-tech: (get-user-category-contribution user CATEGORY_FOOD_TECH),
        total-balance: (ft-get-balance growth-token user)
    })
)

(define-read-only (get-category-name (category uint))
    (if (is-eq category CATEGORY_VERTICAL_FARMING)
        (ok "Vertical Farming")
        (if (is-eq category CATEGORY_LAB_GROWN_MEAT)
            (ok "Lab-Grown Meat")
            (if (is-eq category CATEGORY_CELLULAR_AGRICULTURE)
                (ok "Cellular Agriculture")
                (if (is-eq category CATEGORY_FOOD_TECH)
                    (ok "Food Tech")
                    ERR_INVALID_CATEGORY
                )
            )
        )
    )
)

;; private functions

(define-private (is-valid-category (category uint))
    (or
        (is-eq category CATEGORY_VERTICAL_FARMING)
        (or
            (is-eq category CATEGORY_LAB_GROWN_MEAT)
            (or
                (is-eq category CATEGORY_CELLULAR_AGRICULTURE)
                (is-eq category CATEGORY_FOOD_TECH)
            )
        )
    )
)

;; Initialize contract owner as authorized minter
(map-set authorized-minters CONTRACT_OWNER true)
