# Use your page's wallet

> Let the widget hand a sell's send or a cross-chain transfer's signing to the wallet your page already connected: onSendCrypto and onSolanaWallet.

When your page already has the user's wallet connected, the widget can ask your page to send or
sign instead of asking the user to connect again. You pass one function per hook to
`Rheon.open` (see [Embed the widget](https://docs.rheon.io/integration/ai/embedding/overview.md)); the widget sees that your page offers
it and uses it. Without a hook the widget works on its own: the user sends by hand on a sell, and
on a cross-chain transfer the widget looks for a wallet in the browser itself.

Both hooks follow the same rules:

- **Exactly what is asked.** Send or sign exactly the request, nothing more, nothing changed.
- **Once.** `embed.js` calls a hook at most once per transaction or transfer id on this page;
  a repeat gets the first answer, and a different request under the same id gets `unsupported`.
  The one exception is a refusal saying nothing was sent (`declined`, `failed` or `unsupported`,
  below): it is not kept, so when the user tries again the hook is called again.
  After a reload it can call again, so keep your own record per id and never send twice for one.
- **Say when nothing was sent.** Reject with an `Error` whose `message` is `declined` (the user
  said no), `failed` (the wallet failed) or `unsupported` (the wallet cannot do this) only when
  nothing was sent. Any other rejection, or an answer without the expected result, reads as
  unknown: the widget tells the user to check their wallet, since it may have been sent.
- **A hint, not the result.** Rheon still waits for the money on chain; your server's read of
  the transaction or transfer is the result.

## onSendCrypto: a sell

On a sell paid out to a bank account, the user sends the token to the sell's deposit address.
With `onSendCrypto`, and while more than 2 minutes remain before `expiresAt`, the widget's "Send
with your wallet" hands that send to your page. A card cash-out keeps the manual send, and a
visit with a bound Rheon wallet sends from that wallet instead.

```js
window.Rheon.open({
  url: widgetUrl,
  mode: "overlay",
  onSendCrypto: async (request) => {
    // exactly request.amount of request.asset to request.address
    const hash = await myWallet.sendToken(request);
    return { transactionHash: hash };
  },
});
```

| Field | Meaning |
|---|---|
| `transactionId` | The Rheon transaction this send pays. |
| `chain`, `chainFamily` | The chain, such as `base-sepolia`, and, when present, its family (`evm`, `solana`, `tron`). |
| `asset`, `contract`, `decimals` | The token, and when present its contract on that chain and its decimals. |
| `amount` | The exact amount, a decimal string. Send exactly this, in one transaction. |
| `address` | Where to send. |
| `fromAddress` | When present, the provider accepts the deposit only from this wallet: send from it. |
| `expiresAt` | When the deposit address stops taking this send. |

Resolve with `{ transactionHash }` once the wallet broadcast it, or with `{}` when the wallet gives
no hash. After a `declined`, `failed` or `unsupported` refusal the user can try again, and
your function is called again for the same transaction. A sent or unknown answer is final for
that transaction on this page, so nothing is handed over twice. The user can still send by hand.

## onSolanaWallet: a cross-chain transfer from Solana

On a cross-chain transfer (journey `bridge`) whose source is a Solana wallet, the widget can use
your page's connected Solana wallet. Pass two functions:

```js
window.Rheon.open({
  url: widgetUrl,
  mode: "inline",
  container: document.getElementById("rheon"),
  onSolanaWallet: {
    address: async () => wallet.publicKey.toBase58(),
    signAndSendTransactions: async (request) => {
      const signatures = [];
      for (const base64 of request.transactions) {
        const bytes = Uint8Array.from(atob(base64), (c) => c.charCodeAt(0));
        const tx = VersionedTransaction.deserialize(bytes);
        // signs only the user's slot; any signature already in the transaction stays
        const { signature } = await wallet.signAndSendTransaction(tx);
        signatures.push(signature);
      }
      return { signatures };
    },
  },
});
```

- `address()` resolves with the wallet's account, base58.
- `signAndSendTransactions(request)` gets `transferId`, `chain` (the transfer's source chain),
  `signer` (the account that signs) and `transactions`: the plan's transactions in order, each a
  base64 serialized versioned (v0) transaction. Sign each with `signer`, broadcast it, and
  resolve with `signatures`: one base58 signature per transaction, in order, once all were
  broadcast. Each signature is the transaction's id, its first signature.
- After a `declined`, `failed` or `unsupported` refusal the user can confirm again, and your
  function is called again for the same transfer.

> **Warning:** **Sign only your slot.** A transaction can already carry another signature, such as a one-time
> key the plan needs. The wallet signs only the `signer`'s slot and keeps every other signature. It
> must not change the blockhash, the fee payer or the instructions, and must not add its own (a
> priority fee or a guard instruction): any change voids the other signatures and the transfer
> fails.

The same rule holds when you build a transfer with the API yourself, see
[Cross-chain transfers](https://docs.rheon.io/integration/ai/products/bridge.md).
