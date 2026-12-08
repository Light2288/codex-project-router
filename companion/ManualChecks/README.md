# Manual companion observations

VoiceOver listening is a human check, not an automated pass/fail gate. Do it only
when explicitly requested and a listener is available. It must not run for each
commit, push, build or release.

`VoiceOverObservation.swift.txt` preserves the isolated observation fixture used
for the first redesign. It is reference text, outside every SwiftPM target, and
is not discovered or run by any normal test command. Reusing it means deliberately
preparing a one-off attended fixture; a fixture pass alone never proves speech
output or comprehension. Do not install it permanently in an automatic target.

The separate `npm run companion:manual-ui-check` profile opts into packaged AX
label/action inspection. On the validation Mac, that inspection required an
unlocked session and VoiceOver enabled. This command never enables VoiceOver
itself and is not called by routine tests, build scripts or hooks. It does not
perform or claim a listening test. Native signing, relocation, ownership,
configuration, Keychain and routing checks remain in the automatic package suite.

The prior listening observations remain in
[the validation record](../../docs/validation/companion-first-redesign.md).
