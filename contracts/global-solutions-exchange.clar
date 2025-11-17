(define-constant err-problem-not-found u100)
(define-constant err-solution-not-found u101)
(define-constant err-problem-closed u102)
(define-constant err-unauthorized u103)
(define-constant err-already-voted u104)
(define-constant err-mismatched-problem u105)

(define-data-var problem-counter uint u0)
(define-data-var solution-counter uint u0)

(define-map problems
  { id: uint }
  {
    owner: principal,
    title: (buff 80),
    description: (buff 400),
    bounty: uint,
    is-open: bool,
    created-at: uint,
    winning-solution: (optional uint)
  }
)

(define-map solutions
  { id: uint }
  {
    problem-id: uint,
    author: principal,
    content: (buff 400),
    created-at: uint,
    upvotes: uint
  }
)

(define-map solution-votes
  { solution-id: uint, voter: principal }
  {
    has-voted: bool
  }
)

(define-public (create-problem
    (title (buff 80))
    (description (buff 400))
    (bounty uint)
  )
  (begin
    (var-set problem-counter (+ u1 (var-get problem-counter)))
    (let
      (
        (problem-id (var-get problem-counter))
      )
      (map-insert problems
        { id: problem-id }
        {
          owner: tx-sender,
          title: title,
          description: description,
          bounty: bounty,
          is-open: true,
          created-at: stacks-block-height,
          winning-solution: none
        }
      )
      (ok problem-id)
    )
  )
)

(define-public (update-problem-bounty
    (problem-id uint)
    (new-bounty uint)
  )
  (match (map-get? problems { id: problem-id })
    problem
    (if (is-eq (get owner problem) tx-sender)
        (begin
          (map-set problems
            { id: problem-id }
            (merge problem { bounty: new-bounty })
          )
          (ok true)
        )
        (err err-unauthorized)
    )
    (err err-problem-not-found)
  )
)

(define-public (close-problem
    (problem-id uint)
  )
  (match (map-get? problems { id: problem-id })
    problem
    (if (is-eq (get owner problem) tx-sender)
        (if (get is-open problem)
            (begin
              (map-set problems
                { id: problem-id }
                (merge problem { is-open: false })
              )
              (ok true)
            )
            (ok false)
        )
        (err err-unauthorized)
    )
    (err err-problem-not-found)
  )
)

(define-public (reopen-problem
    (problem-id uint)
  )
  (match (map-get? problems { id: problem-id })
    problem
    (if (is-eq (get owner problem) tx-sender)
        (if (not (get is-open problem))
            (begin
              (map-set problems
                { id: problem-id }
                (merge problem { is-open: true })
              )
              (ok true)
            )
            (ok false)
        )
        (err err-unauthorized)
    )
    (err err-problem-not-found)
  )
)

(define-public (propose-solution
    (problem-id uint)
    (content (buff 400))
  )
  (match (map-get? problems { id: problem-id })
    problem
    (if (get is-open problem)
        (begin
          (var-set solution-counter (+ u1 (var-get solution-counter)))
          (let
            (
              (solution-id (var-get solution-counter))
            )
            (map-insert solutions
              { id: solution-id }
              {
                problem-id: problem-id,
                author: tx-sender,
                content: content,
                created-at: stacks-block-height,
                upvotes: u0
              }
            )
            (ok solution-id)
          )
        )
        (err err-problem-closed)
    )
    (err err-problem-not-found)
  )
)

(define-public (accept-solution
    (problem-id uint)
    (solution-id uint)
  )
  (match (map-get? problems { id: problem-id })
    problem
    (if (is-eq (get owner problem) tx-sender)
        (if (get is-open problem)
            (match (map-get? solutions { id: solution-id })
              solution
              (if (is-eq (get problem-id solution) problem-id)
                  (begin
                    (map-set problems
                      { id: problem-id }
                      (merge problem
                        {
                          is-open: false,
                          winning-solution: (some solution-id)
                        }
                      )
                    )
                    (ok true)
                  )
                  (err err-mismatched-problem)
              )
              (err err-solution-not-found)
            )
            (err err-problem-closed)
        )
        (err err-unauthorized)
    )
    (err err-problem-not-found)
  )
)

(define-public (upvote-solution
    (solution-id uint)
  )
  (match (map-get? solutions { id: solution-id })
    solution
    (match (map-get? solution-votes { solution-id: solution-id, voter: tx-sender })
      existing
      (err err-already-voted)
      (let
        (
          (new-upvotes (+ u1 (get upvotes solution)))
        )
        (map-insert solution-votes
          { solution-id: solution-id, voter: tx-sender }
          { has-voted: true }
        )
        (map-set solutions
          { id: solution-id }
          (merge solution { upvotes: new-upvotes })
        )
        (ok new-upvotes)
      )
    )
    (err err-solution-not-found)
  )
)

(define-read-only (get-problem
    (problem-id uint)
  )
  (map-get? problems { id: problem-id })
)

(define-read-only (get-solution
    (solution-id uint)
  )
  (map-get? solutions { id: solution-id })
)

(define-read-only (get-problem-count)
  (var-get problem-counter)
)

(define-read-only (get-solution-count)
  (var-get solution-counter)
)

(define-read-only (get-problem-winning-solution
    (problem-id uint)
  )
  (match (map-get? problems { id: problem-id })
    problem
    (get winning-solution problem)
    none
  )
)

(define-read-only (get-solution-upvotes
    (solution-id uint)
  )
  (match (map-get? solutions { id: solution-id })
    solution
    (some (get upvotes solution))
    none
  )
)

(define-read-only (get-current-height)
  stacks-block-height
)
