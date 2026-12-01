# Checkpoint 5 verification evidence

`SharedInputs.json` records the common expected traces and settlement replay.
`SharedCheck.lean` projects each implementation into the common record and checks
four equalities with kernel-checked `decide`. The code uses neither project's
written expectations as its projector output. The two factual replays are
evaluated from their recorded inputs before the single request substitution.

The project manifests list SHA-256 for Lean source and build configuration.
Run `shasum -a 256 -c <manifest>` in the corresponding project. TER's own
`SHA256SUMS` also checks the canonical and methodology inputs. The frozen
Revision 4 proposal SHA-256 is
`1cfed746e453e83dfa8575274c9e383af6c7efbcc524d1024ed4af9bd88a45f9`.

Build both projects with their pinned toolchain. The sources compared here came
from fresh project builds in temporary directories. The competitor dependency
cache was copied locally and its nine checked-out revisions matched the lockfile.

From the evidence directory, point the variables at the built project copies.

```sh
cp5_ter_path=$(cd "$cp5_ter_project" && lake env printenv LEAN_PATH)
cp5_competitor_path=$(cd "$cp5_competitor_project" && lake env printenv LEAN_PATH)
LEAN_PATH="$cp5_ter_path:$cp5_competitor_path" lean SharedCheck.lean
LEAN_PATH="$cp5_ter_path" lean ter-all-audit.lean
LEAN_PATH="$cp5_competitor_path" lean competitor-all-audit.lean
```

`metrics.json` gives physical and comment-free nonblank lines by file and group.
Definition lines include types and instances. Theorem lines include their
statements and proof bodies. Generated artifacts, imported libraries, and the
comparison harness are outside the project line counts. The audit listings
cover the explicit theorem declarations in those counts. The competitor's
original audit is separately recorded for comparison.

TER passed `leanchecker --fresh -v TERFlagship1`. The competitor passed
`leanchecker -v IndependentArch` for its 11 project modules.
