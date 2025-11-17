# Global Solutions Exchange 🌍

A Clarity smart contract for exchanging solutions to global challenges.  
Anyone can post a problem, attach a bounty, and accept community-submitted solutions. Others can propose solutions and upvote the best ideas.

---

## Contract Overview 🧩

**Contract name**

- `global-solutions-exchange`

**Core ideas**

- Problems represent global challenges with an optional bounty.
- Solvers propose solutions linked to a specific problem.
- Problem owners can accept a winning solution and close the problem.
- The community can upvote solutions to surface the most useful contributions.

---

## Data Model 🗂️

### Problems

Stored in the `problems` map:

- `id: uint` – sequential identifier
- `owner: principal` – creator of the problem
- `title: (buff 80)` – short title
- `description: (buff 400)` – longer description
- `bounty: uint` – numeric bounty value (accounting only, no on-chain transfers in this contract)
- `is-open: bool` – whether new solutions can still be proposed
- `created-at: uint` – block height when the problem was created (`stacks-block-height`)
- `winning-solution: (optional uint)` – id of the accepted solution, if any

### Solutions

Stored in the `solutions` map:

- `id: uint` – sequential identifier
- `problem-id: uint` – associated problem
- `author: principal` – solution author
- `content: (buff 400)` – solution description
- `created-at: uint` – block height when the solution was created
- `upvotes: uint` – number of upvotes

### Solution votes

Stored in the `solution-votes` map to prevent double voting:

- key: `{ solution-id: uint, voter: principal }`
- value: `{ has-voted: bool }`

---

## Public Functions ⚙️

### Create a problem

```clarity
(define-public (create-problem (title (buff 80)) (description (buff 400)) (bounty uint) ...)
```

Usage (REPL):

```clarity
(contract-call? .global-solutions-exchange create-problem 0x7469746c65 0x6465736372697074696f6e u100)
```

Returns: `(ok problem-id)` on success.

---

### Update bounty

```clarity
(define-public (update-problem-bounty (problem-id uint) (new-bounty uint)) ...)
```

- Only the `owner` of the problem can update its bounty.

---

### Close / reopen a problem

```clarity
(define-public (close-problem (problem-id uint)) ...)
(define-public (reopen-problem (problem-id uint)) ...)
```

- Only the `owner` can close or reopen.
- Closing a problem prevents new solutions from being proposed.

---

### Propose a solution

```clarity
(define-public (propose-solution (problem-id uint) (content (buff 400))) ...)
```

- Requires the problem to exist and be open.
- Returns `(ok solution-id)` on success.

---

### Accept a solution

```clarity
(define-public (accept-solution (problem-id uint) (solution-id uint)) ...)
```

- Only the problem `owner` can accept a solution.
- The solution must belong to the same `problem-id`.
- Marks the problem as closed and sets `winning-solution`.

---

### Upvote a solution

```clarity
(define-public (upvote-solution (solution-id uint)) ...)
```

- Any principal can upvote a solution once.
- Stores a vote record in `solution-votes`.
- Increments `upvotes` on the solution and returns the new upvote count.

---

## Read-only Functions 🔍

```clarity
(define-read-only (get-problem (problem-id uint)) ...)
(define-read-only (get-solution (solution-id uint)) ...)
(define-read-only (get-problem-count) ...)
(define-read-only (get-solution-count) ...)
(define-read-only (get-problem-winning-solution (problem-id uint)) ...)
(define-read-only (get-solution-upvotes (solution-id uint)) ...)
(define-read-only (get-current-height) ...)
```

Examples:

```clarity
(contract-call? .global-solutions-exchange get-problem u1)
(contract-call? .global-solutions-exchange get-solution u1)
(contract-call? .global-solutions-exchange get-problem-count)
(contract-call? .global-solutions-exchange get-solution-upvotes u1)
(contract-call? .global-solutions-exchange get-current-height)
```

---

## Setup & Usage 🚀

1. **Create a new Clarinet project**

   ```bash
   clarinet new global-solutions-exchange
   ```

2. **Add the contract**

   - Save the Clarity contract as:
     - `contracts/global-solutions-exchange.clar`
   - Add the contract entry to `Clarinet.toml`:

     ```toml
     [contracts.global-solutions-exchange]
     path = "contracts/global-solutions-exchange.clar"
     epoch = "latest"
     ```

3. **Normalize line endings (Windows / PowerShell)**

   From the project root:

   ```powershell
   (Get-Content "contracts/global-solutions-exchange.clar" -Raw).Replace("`r`n", "`n") | Set-Content "contracts/global-solutions-exchange.clar" -NoNewline
   ```

4. **Check the contract**

   ```bash
   clarinet check
   ```

5. **Interact via Clarinet console**

   ```bash
   clarinet console
   ```

   Then call functions like:

   ```clarity
   (contract-call? .global-solutions-exchange create-problem 0x7469746c65 0x6465736372697074696f6e u100)
   (contract-call? .global-solutions-exchange propose-solution u1 0x736f6c7574696f6e)
   (contract-call? .global-solutions-exchange upvote-solution u1)
   ```

---

## Notes 📝

- This contract tracks bounties numerically but does not move STX or tokens.
- `stacks-block-height` is used instead of the deprecated `block-height`.
- You can extend this with token transfers, reputation systems, or DAO-style governance around problem funding and solution selection.
