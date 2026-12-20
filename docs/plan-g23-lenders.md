# PLAN: G23 — A bank beside the loan sharks

**Librarian type:** plan
**Status:** building (2026-12-20). Supersedes the dated note in `plan-g2-map.md` that let both lenders be repaid anywhere.

## Asked (operator, 2026-12-20)

Add a bank. Banks want to see a profit history, charge less, and allow only one loan at a time. Loan sharks lend even to someone already in debt, and are harder to repay as they are not everywhere. A bank that is not paid impounds the ship: game over. Unpaid loan sharks follow the Captain; if they find them there is a brawl and possibly game over, or they simply try to assassinate the Captain.

## Choices made here (all numbers are first guesses, in `rules.json`)

- **Sharks:** paid only at their own places in Grenzstern (as in G2). They lend at any port, again and again, once a visit each.
- **Bank:** reached from any port, paid from anywhere. Lends 2,000 cr against 2,200, due in 20 days. Refuses anyone who owes anybody, and anyone without ten days of accounts showing cash less debts up by 500 cr.
- **Bank unpaid:** warned in the last three days; the day after the due date the ship is impounded and the game ends.
- **Sharks unpaid:** the debt still grows and collectors still take crates. Each arrival in port there is a chance they find the Captain: mostly a brawl (lose it and it may be the end), sometimes a knife with no warning (which may kill).
- A shark killing ends the game even before the spy case closes: the operator asked for it here. Deaths in other fights still wait for the case (see `plan-g22-brawl.md`).

## Softened, 2026-12-20 (operator agreed)

The test players died 26 (job work) and 91 (botany) times in 100 games, all at the sharks' hands. Now: they find a late payer 1 arrival in 6 (was 2); the first two meetings are a beating and money taken, with no knife and no death; only from the third can they kill; and before the spy case closes nobody dies at their hands. The count is kept on the debt (`met`), so it starts again with a new loan.
