# Encrypted CKD risk scorer (Niobium Encrypted Compute Hackathon, Dec 10 2026)

Use the `fhe-application-design` skill (installed in .claude/skills/) and follow its stages.
niobium-client lives beside this folder at ../niobium-client.

## Design decisions already made (confirm in the skill's stages, don't silently override)
- Data: UCI Chronic Kidney Disease (id 336), ~8 features (sc, bu, hemo, al, sg, htn, bp, age);
  median-impute; synthetic panel of 32,768 patients generated from it, clearly labelled synthetic. No clinical claims.
- Reference: plaintext logistic regression (scikit-learn). Client standardizes features before encrypting.
- Encrypted circuit: logit = b + sum(w_i * x_i), plaintext weights on the server, depth 1.
  Sigmoid is applied by the client after decryption (no polynomial approximation).
- Packing: column-major, one ciphertext per feature, one patient per slot (see dsl_fhe/examples/fraud-flag).
  Ring dim 2^16 (Fog hardware), 32,768 slots. Aim for no rotation keys and no relinearization key.
- ~16 canary slots with known logits as an integrity check.
- Path: nb DSL (dsl_fhe/), templates fraud-flag + ml-inference-fhe; OpenFHE C++ track as fallback.

## Quantum-safe layer
- Security level: use HEStd_128_quantum. GOTCHA: dsl_fhe/xcomp/codegen.py SEC_MAP only knows
  not_set / 128|192|256-classic and silently falls back to 128-classic for anything else.
  Add "128-quantum": "HEStd_128_quantum" locally and grep the generated C++ to verify.
- Request integrity: ML-DSA-65 signatures via OpenSSL 3.5+ CLI ($(brew --prefix openssl@3)/bin/openssl).
- Secret key at rest: AES-256-GCM with the key wrapped by ML-KEM-768 (openssl pkeyutl -encap).
- Transport: check whether api.niobium.co negotiates X25519MLKEM768; record result in the threat model.
- Round decrypted scores before sharing (CKKS key-recovery risk from raw decryptions).

## Deliverables for judging
Fog run whose encrypted output matches the plaintext twin; total wall time (transfer + compute);
threat model table marking each step quantum-safe / depends / procedure; 3-minute demo.
