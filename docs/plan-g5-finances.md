# G5: the finances page

**Librarian type:** plan
**Status:** approved as part of `game-slice-test-plan.md`, 2026-12-14.

Row 21, at the top of the Money tab. Two bars on one scale, each part also listed in words.

| Bar | Part | Colour |
|---|---|---|
| You have | Cash in hand | green |
| | Pay due for the job in hand | lighter green |
| | Goods aboard, priced from your last visit to the chosen destination | gold |
| | Goods aboard with no such visit: priced at the usual figure | blue |
| You owe | Debts as they stand (the lender's interest included) | red |
| | What late payment would add | lighter red |

- The destination is where the ship is going, else where the job goes, else chosen on the page.
- The game remembers the sell prices seen at each place visited (save version 10). A remembered price is what was seen, not a promise.
- No rule changes.

## Results, 2026-12-14
Built. Full tests pass. My reading of "money in stock as gold": gold is what the goods would fetch at prices you have seen; what you paid for them is stated in words, so profit shows.
