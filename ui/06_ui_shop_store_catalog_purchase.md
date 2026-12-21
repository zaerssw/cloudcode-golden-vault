# Shop UI with a stable purchase state

For a store, pet index or equipment catalog. Start with the selection and price relationship. Give the primary action a fixed home even while items load.

## Layout
- Wide view: category row above a scrolling catalog and an adjacent selection panel. Place art first, then the name and meaningful differences. Keep the price beside the action.
- Compact view: selecting a tile opens a detail sheet. Keep its title and purchase row fixed. Scroll only the middle. Back restores category, scroll position and selected item ID.
- Compute columns from measured inner width after padding and scrollbar space. For width W, minimum card width M and gap G use max(1, floor((W+G)/(M+G))). Divide the remaining width after gaps across those columns. At 344 px, M=104 and G=8 give three columns.

## Transaction states
1. Show unavailable price as a loading state, never zero. Use a visible owned badge separate from the currently equipped mark.
2. For an in-game currency purchase, send the selected ID and a request identifier. Freeze that item's action during the request. The server checks the price, balance and prior fulfillment.
3. Route replies by request and item ID. A late response for A updates A while the player browses B. Reconcile a timeout using authoritative inventory before offering another charge.
4. Show insufficient funds, expired offer or unavailable item inline. Keep the item selected. Reward animations follow confirmed ownership. Real-money products require their own platform purchase and receipt flow.

Try a double tap, switching categories during a purchase, closing and reopening after a timeout, and a price change. Verify one grant and one debit, with the visible selection unchanged by stale replies.
