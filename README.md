# Kura Safi

A ballot box for a class or a club, where a changed vote is easy to spot.

**Try it, then try to cheat:** https://bredan-nduko.vercel.app/demo/kura-safi/

Every vote is a block that contains the SHA-256 fingerprint of the block before it. Checking the
box works all of the fingerprints out again. If someone edits, removes or reorders an old vote,
the check names the first vote that doesn't add up.

- One vote per voter code. The box keeps the code's fingerprint, not the code.
- The newest fingerprint is kept separately, so rebuilding the whole box is caught too.

This is a demonstration. Real elections need far more: checked voter lists, secret ballots,
independent observers and an audit on paper.

## Run it

```bash
npm start      # http://localhost:8080
npm test
```

There is nothing to install. The page is plain HTML and JavaScript in `frontend/`.

## Earlier experiment

`backend/`, `contracts/`, `database/` and `scripts/` hold a first attempt with Ethereum smart
contracts and face and fingerprint checks. Those checks are only simulated, and nothing on the
page uses them.
