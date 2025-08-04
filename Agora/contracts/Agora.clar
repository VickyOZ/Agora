;; Agora - Decentralized Social Governance Platform
;; A Bitcoin-secured platform for community governance and social coordination

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_VOTED (err u102))
(define-constant ERR_VOTING_ENDED (err u103))
(define-constant ERR_INSUFFICIENT_REPUTATION (err u104))
(define-constant ERR_INVALID_VOTING_PERIOD (err u105))

;; Data Variables
(define-data-var proposal-counter uint u0)
(define-data-var min-reputation-to-propose uint u100)
(define-data-var voting-period uint u1008) ;; ~1 week in blocks

;; Data Maps
(define-map proposals
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    start-block: uint,
    end-block: uint,
    votes-for: uint,
    votes-against: uint,
    executed: bool,
    proposal-type: (string-ascii 20) ;; "governance", "social", "funding"
  }
)

(define-map user-votes
  {proposal-id: uint, voter: principal}
  {vote: bool, weight: uint}
)

(define-map user-reputation
  principal
  uint
)

(define-map user-profiles
  principal
  {
    username: (string-ascii 50),
    bio: (string-ascii 200),
    joined-block: uint,
    posts-count: uint
  }
)

(define-map posts
  uint
  {
    author: principal,
    content: (string-ascii 500),
    timestamp: uint,
    likes: uint,
    proposal-id: (optional uint)
  }
)

(define-data-var post-counter uint u0)

;; Reputation Management
(define-public (initialize-reputation (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (map-set user-reputation tx-sender amount)
    (ok true)
  )
)

(define-private (award-reputation (user principal) (amount uint))
  (let ((current-rep (default-to u0 (map-get? user-reputation user))))
    (map-set user-reputation user (+ current-rep amount))
    true
  )
)

(define-read-only (get-reputation (user principal))
  (default-to u0 (map-get? user-reputation user))
)

;; User Profile Management
(define-public (create-profile (username (string-ascii 50)) (bio (string-ascii 200)))
  (let ((current-block stacks-block-height))
    (begin
      (map-set user-profiles tx-sender {
        username: username,
        bio: bio,
        joined-block: current-block,
        posts-count: u0
      })
      (map-set user-reputation tx-sender u10) ;; Starting reputation
      (ok true)
    )
  )
)

(define-read-only (get-profile (user principal))
  (map-get? user-profiles user)
)

;; Proposal System
(define-public (create-proposal 
  (title (string-ascii 100)) 
  (description (string-ascii 500))
  (proposal-type (string-ascii 20)))
  (let (
    (proposal-id (+ (var-get proposal-counter) u1))
    (user-rep (get-reputation tx-sender))
    (start-block stacks-block-height)
    (end-block (+ stacks-block-height (var-get voting-period)))
  )
    (asserts! (>= user-rep (var-get min-reputation-to-propose)) ERR_INSUFFICIENT_REPUTATION)
    (map-set proposals proposal-id {
      title: title,
      description: description,
      proposer: tx-sender,
      start-block: start-block,
      end-block: end-block,
      votes-for: u0,
      votes-against: u0,
      executed: false,
      proposal-type: proposal-type
    })
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

(define-public (vote-on-proposal (proposal-id uint) (vote bool))
  (let (
    (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
    (voter-rep (get-reputation tx-sender))
    (current-block stacks-block-height)
  )
    (asserts! (<= current-block (get end-block proposal)) ERR_VOTING_ENDED)
    (asserts! (is-none (map-get? user-votes {proposal-id: proposal-id, voter: tx-sender})) ERR_ALREADY_VOTED)
    
    ;; Record the vote
    (map-set user-votes {proposal-id: proposal-id, voter: tx-sender} {vote: vote, weight: voter-rep})
    
    ;; Update proposal vote counts
    (map-set proposals proposal-id 
      (if vote
        (merge proposal {votes-for: (+ (get votes-for proposal) voter-rep)})
        (merge proposal {votes-against: (+ (get votes-against proposal) voter-rep)})
      )
    )
    
    ;; Award participation reputation
    (award-reputation tx-sender u1)
    (ok true)
  )
)

;; Social Features
(define-public (create-post (content (string-ascii 500)) (proposal-id (optional uint)))
  (let (
    (post-id (+ (var-get post-counter) u1))
    (user-profile (unwrap! (get-profile tx-sender) (err u106)))
  )
    (map-set posts post-id {
      author: tx-sender,
      content: content,
      timestamp: stacks-block-height,
      likes: u0,
      proposal-id: proposal-id
    })
    
    ;; Update user's post count
    (map-set user-profiles tx-sender (merge user-profile {posts-count: (+ (get posts-count user-profile) u1)}))
    
    (var-set post-counter post-id)
    (award-reputation tx-sender u2) ;; Award reputation for posting
    (ok post-id)
  )
)

(define-public (like-post (post-id uint))
  (let ((post (unwrap! (map-get? posts post-id) (err u107))))
    (map-set posts post-id (merge post {likes: (+ (get likes post) u1)}))
    (award-reputation (get author post) u1) ;; Award reputation to post author
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? user-votes {proposal-id: proposal-id, voter: voter})
)

(define-read-only (get-post (post-id uint))
  (map-get? posts post-id)
)

(define-read-only (get-proposal-count)
  (var-get proposal-counter)
)

(define-read-only (get-post-count)
  (var-get post-counter)
)

;; Administrative functions
(define-public (set-min-reputation (new-min uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (ok (var-set min-reputation-to-propose new-min))
  )
)

(define-public (set-voting-period (new-period uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (> new-period u0) ERR_INVALID_VOTING_PERIOD)
    (ok (var-set voting-period new-period))
  )
)