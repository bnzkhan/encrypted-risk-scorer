@AGENTS.md

# Encrypted CKD risk scorer (Niobium Encrypted Compute Hackathon, Dec 10 2026)

Use the `fhe-application-design` skill (installed in .claude/skills/) and follow its stages.
Build and run everything on the event VM through ./vm.sh, as AGENTS.md says. Implementation path: OpenFHE C++.

## Design decisions already made (confirm in the skill's stages, don't silently override)
- Data: UCI Chronic Kidney Disease (id 336), ~8 features (sc, bu, hemo, al, sg, htn, bp, age);
  median-impute; synthetic panel of 32,768 patients generated from it, clearly labelled synthetic. No clinical claims.
- Reference: plaintext logistic regression (scikit-learn). Client standardizes features before encrypting.
- Encrypted circuit: logit = b + sum(w_i * x_i), plaintext weights on the server, depth 1.
  Sigmoid is applied by the client after decryption (no polynomial approximation).
- Packing: column-major, one ciphertext per feature, one patient per slot.
  Ring dim 65536 (Fog requirement), 32,768 slots. Aim for no rotation keys and no relinearization key.
- ~16 canary slots with known logits as an integrity check.
- Baseline to beat: niobium-client's mult example ran on the Fog in 3.1 s total, 11.5 MB upload.

## Quantum-safe layer
- Security level: SetSecurityLevel(HEStd_128_quantum) with SetRingDim(65536), depth 1.
  Already tested: same 130-bit modulus and same result as HEStd_128_classic. Confirm the Fog accepts it.
- Request integrity: ML-DSA-65 signatures. The VM system openssl is 3.0 (no ML-DSA/ML-KEM); use ~/openssl35/bin/openssl on the VM (OpenSSL 3.5.4).
- Secret key at rest: AES-256-GCM with the key wrapped by ML-KEM-768 (openssl pkeyutl -encap).
- Transport (verified Dec 10): Fog servers negotiate X25519MLKEM768. Run every Fog step with
  `export LD_LIBRARY_PATH=$HOME/openssl35/lib` so fog and nbcc_fhetch_replay use OpenSSL 3.5 (PQ by default).
  ~/openssl35/ssl/certs is linked to /etc/ssl/certs for certificate verification. Never disable verification.
  Previously: check whether api.niobium.co and the Fog worker hosts negotiate X25519MLKEM768;
  record the result in the threat model.
- Round decrypted scores before sharing (CKKS key-recovery risk from raw decryptions).

## Deliverables for judging
Fog run whose encrypted output matches the plaintext twin; total wall time (transfer + compute);
threat model table marking each step quantum-safe / depends / procedure; 3-minute demo.
