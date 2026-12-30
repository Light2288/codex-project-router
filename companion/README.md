# Companion operational controls

For installation and everyday use, start with the [project README](../README.md).
The [operating guide](../docs/operating-guide.md) covers private configuration,
standalone CLI commands, compatibility, and recovery procedures.

The app bundle includes the navy app/header icon and a monochrome menu-bar
template with normal/Retina representations. Artwork and regeneration instructions
are in the [branding guide](../assets/branding/README.md). Branding is decorative;
the controls' text remains the authority for routing status.

The companion uses bundled router modules through an installed Node 24 executable.
Private router configuration remains in its original location, outside all Git
checkouts and application bundles. Routine inspection, startup and recovery
controls never retrieve credentials,
execute the provider authentication helper, or preflight destinations. Explicit
account setup reads native item metadata and can add a new item through a concealed
native entry field; existing secret values are not retrieved by setup.

Select informational text in the companion's windows, sheets, alerts, or
configuration-destination instructions and press **⌘C** to copy the selection.
Selection works within each text block. Buttons keep their normal actions, and
the API-key field remains concealed.

## Local bridge

`src/companion.js` exports `inspectCompanion({configPath, browseHome})` and
`runCompanionControl({action, configPath, expectedContext})`.

`configPath` is an absolute canonical path. For browsing without a configuration,
pass `configPath: null` and an explicit absolute normal Codex `browseHome`.
Selected configurations use their own `codexHome` and activation directory.
Inspection reads current state without changing configuration or mappings.

Run `node src/companion-cli.js` with one JSON object on stdin. The request has
`schemaVersion: 1` and an inspect, activation, rollback, setup or assignment action.
Inspection accepts `configPath` and optional absolute `browseHome`; the latter is
required for a null selection and preserves catalog browsing at a genuinely absent
selected destination. A valid selected configuration always supplies its own home.
Unsafe/unavailable configuration evidence never triggers the missing-file fallback.
Mutations require `configPath` and the exact fresh inspection `expectedContext`:
`{configPath,codexHome,providerId,listenPort}`. No shell is required.

The CLI accepts at most 16 KiB for inspection/activation/rollback. The one-shot
`setup_preview` and `setup_commit` actions accept at most 1 MiB, with no key values.
Every action emits exactly one JSON envelope, at most 1 MiB:
`{schemaVersion:1,ok:true,result}` or
`{schemaVersion:1,ok:false,error:{code,message}}`. Failures exit nonzero with
fixed safe errors. Overflow fails without a partial catalog. The existing
`src/cli.js` commands and status output are unchanged.

Inspection separates configuration, provider and catalog outcomes. Configuration
is `missing`, `valid`, `invalid`, or `unavailable`; a valid selection includes its
canonical path and `legacy`, `credential` or `accounts` mode, independent
`setupState` (`ready`, `required`, `migration_required`, `invalid`) and optional
`defaultAccount` ID/display name. Provider state is `direct`,
`router`, `conflict`, or `unavailable`, with independent `proxyReady`,
`recoveryRequired`, and `recordPhase`. A provider/recovery failure retains the
selected context and any independently readable catalog.

Catalog entries contain `{id,name,routeAlias,routeState}`, with optional safe
`account` ID/display name and `assignmentKind` (`override`, `inherited`,
`legacy_inherited`, `target_missing`) for schema 2. Full references and endpoints
are restricted to explicit setup preview. They use current
`local-projects`, validate UUID key/record agreement and string names, and sort
by name then ID. Routing keeps exact existing mapping keys. Unmapped projects
have null aliases; missing credential targets are `target_missing` in credential
mode. Configured projects absent from the catalog remain `catalog_missing`, with
an empty name: display these as explicitly unresolved projects with their IDs.
Malformed/unreadable catalogs return `unavailable` with no fresh entries.

`revision` is private comparison metadata for configuration identity, effective
provider state and validated activation-record identity/phase. Never render or
log it. It excludes raw provider bytes and authentication values. Provider URL
changes within an already conflicting state cannot create usable confirmation.
`inspectActivation(configPath)` exports `{context,revision,recordPhase,status}`;
the historical `status(configPath)` returns only its unchanged status object.

Activation and rollback freshly validate the exact expected context before
delegating to existing controls. Activation still requires matching listener
fingerprint readiness. Rollback works offline and tolerates unrelated mapping
changes while preserving the selected recovery context. Existing helper locks,
backup validation, URL-only editing and compare-before-replace remain
authoritative; there is no cross-file transaction against external editors.

Readiness proves neither desktop-loaded settings nor gateway/key acceptance.
Restart Codex manually after provider changes and explicitly confirm a working
response. Native lifecycle and recovery controls are documented with the app.

## Native account setup

The main window has **Overview**, **Projects** and **Setup**, with **Recovery**
always available in the sidebar. A connection is a service API address and key
reference saved with a recognizable name. The UI uses “connection”; configuration
fields, CLI operations and internal types retain their compatible `account` names.
The default connection handles identified projects without an override and all
identified projects while routing is Off. The original Codex connection is a
separate retained destination for proven projectless requests and recovery.

Startup shows **Checking saved setup…** until inspection completes. **Create a
new setup** is the ordinary first-use action; it allocates a private destination.
Welcome explains that setup saves choices without starting the router or changing
Codex's connection. Its **Save location** section keeps the optional storage
choice available: it shows the actual parent folder for new setups, derived from
the current workspace, with each setup saved in its own folder inside it. Use
that default or another private folder for separate setups or local configuration
organisation. The file stores connections,
key references and project assignments; key values stay in macOS Keychain.
**Choose a different save location…** opens the native Save panel for an absent
JSON file outside Git and app bundles. **Open an existing setup…** opens a saved
file. Ready settings enter Overview; incomplete and legacy settings open their
relevant guide. A missing remembered file shows **Saved setup not found** with
its location, Open and Check again. Inspection never recreates it or claims that
Codex's original connection was restored. Unsafe files and outstanding recovery
remain distinct. Renamed backups are not scanned.

The guide first asks you to **Identify Codex's current API key**, then asks for
connection details, the connection key, an explicit default and review. This
first key lets Project Router recognise incoming Codex requests; it does not
choose the connection used for projects without an override. Those outgoing
connections and their default come later. The same key can serve both roles.
Codex must already be configured with a compatible API service and key. The app
does not perform that setup, change Codex authentication, or create a provider
account. ChatGPT subscription sign-in cannot be selected or mixed with API
connections across projects. First-use entry errors retain their original message
and, where appropriate, conditional prerequisite advice and **Check Codex setup
again**. After configuring Codex, check again and choose **Create a new setup**.
Recovery and unsafe/private-state errors retain priority.

**Find Codex's key automatically** recognises a supported fixed helper reference
without executing it or retrieving the key value. Finding a candidate does not
confirm it: its location stays visible, and **Key details** opens its Service and
Account metadata when needed. Choose **Confirm this is Codex's key** explicitly.
Confirmation appears immediately after the action with a checkmark and text;
the selected item's action becomes **Confirmed**. One current confirmation stays
visible when manual results disappear or the alternative is collapsed. A search
or failed retry does not replace the confirmed choice or test provider access.
Unsupported recognition is distinct from a recognised item that cannot be found.
**Choose the saved key yourself…** is the collapsed manual alternative; opening
it does not search or select a key.

The shared saved-key picker shows its location, **Choose another Keychain…**, optional
**Advanced search options**, then **Search saved keys** and results. Service and
Account filters match exact saved-item attributes, not the connection name or
API address; leave them blank when unknown. Advanced also permits a full path.
The native chooser selects one existing file without changing the default
Keychain or search list. Selection does not search, create a Keychain or grant
secret access; existing supported-path/ownership checks remain authoritative.
Cancelling leaves the prior search and confirmed choice intact. Changed options
invalidate results and require an explicit new search.
The initial default location is a search target, resolved only on Search; it does
not establish availability or access. Choosing another file is optional when the
key is in that default location. Step 1 retains a chosen search path while its
manual alternative is collapsed/reopened in the same guide; that browsing path
is not added to saved drafts or shared with an outgoing connection's picker.
Manual results keep Service and Account visible to distinguish items. Service is
the label saved by the app/service; Account identifies its saved entry and need
not be a sign-in account or email.

Search uses one supported default user Keychain or the explicit selected file,
never a silent fallback or all Keychains. Results identify the scope and expose
metadata only. Explicit selection confirms the Codex item or chooses **Use this
key for this connection**, according to the current role. Unusable rows contribute
an omission count. No default Keychain, denied access, cancellation, unsupported
scope, ambiguity and successful zero matches have distinct feedback. Native status
numbers remain selectable in **Technical details**, outside the primary message.

**Paste an API key** shows a concealed field immediately below the method choices.
The key is created only on final **Save setup** / **Import connections**.
**Advanced — where to save this key** accepts a supported user-owned file-backed
Keychain path when needed; this does not change the Mac's default Keychain or
search list. Native creation is add-only with access for its executable and the
fixed `/usr/bin/security` reader, without an all-applications grant or explicit
unlock. Existing items are never updated/deleted. Data Protection/iCloud-only
items are unsupported. File-backed Security/ACL SDK deprecation diagnostics are
an intentional compatibility cost and are not suppressed.

On Step 1, **Next** stays disabled until a valid Codex key choice is confirmed;
finding a suggestion or listing results is insufficient. Its hint explains the
requirement. **Next** still validates the step before advancing, and later steps
retain their existing validation. **Back** preserves current choices; final review
shows original/project key roles, complete API prefix, default and save location.
**Save setup** reaches **Setup saved — ready to start** without Start, activation,
Codex restart or project routing On. Saving a connection/default requires fresh
same-context Direct state, resolved recovery/operations, no owned child and an
independently empty selected port, rechecked under the existing lease. Off alone
cannot authorize saving, Stop or Quit. Read-only review remains available while
routing runs. The next explicit **Start router (routing Off)** loads saved state.

**Save and finish later** preserves one non-secret task/context-bound draft, not
runnable partial configuration. It preserves pending account identity and a
custom new-Keychain path; pasted values are cleared and must be re-entered.
Close offers **Finish later**, **Discard setup**, or **Keep working**; mutation
and guarded Quit obligations take precedence. Discard removes only the chosen
unfinished progress. A later **Add a connection…** draft leaves the ready setup usable
and preserves its default/assignments. **Choose default…** is a separate task with
**Save default connection**. Changed source/context requires fresh review.

In **Overview**, **Start router (routing Off)** starts only the app-owned router.
**Connect Codex…** is a separate provider-wide activation, with a native consent
alert explaining project identity, listener dependence and manual restart. Quit
and reopen Codex yourself, send a message, and use **I restarted Codex and received
a routed response** only after a working reply. The required check stays visible
outside optional connection details. On/Off changes preserve saved assignments;
Off still depends on the listener and is not a direct bypass. Saved/running default
differences and uncertain mode remain visible without a universal “working” badge.

Use **Projects** to search, inspect and choose connections. **Setup** contains
**Add a connection…**, **Choose default…**, **Open another setup…** and optional
Node runtime selection under **Advanced**. Required runtime problems appear
without opening Advanced. Unfinished later tasks can be resumed while the saved
ready setup remains usable.

Use **Recovery** to restore the original connection, manually restart Codex,
confirm a direct reply when required, then stop the owned router when allowed.
The app preserves the proven-direct start-only Stop exception and guarded idle
Quit exception. Closing the window keeps the app/router running; reopen through
**Open Project Router…** in the menu bar. Quit performs a separate safety check;
**Show steps to quit** opens the current blocker without retrying Quit. A changed
blocker moves guidance once; an identical poll should leave focus alone. The
final foreground validation of that focus behavior is recorded as pending in the
[new redesign validation](../docs/validation/companion-first-redesign.md).

Draft state is separate from schema-2 config, the companion journal and native
creation receipts. During replacement, fixed `.setup-draft-recovery.json` holds
validated prior progress as recovery evidence, not a second resumable slot.
Leftover/unsafe evidence blocks normal draft operations. Preserve and inspect it;
do not delete it to bypass an error. Publication failures distinguish not
published, uncertain, and published-with-cleanup-error outcomes. A configuration
may already be saved when draft cleanup fails: follow attention guidance, never
recreate a key on that basis.

Imports preserve complete endpoint/reference pairs, unused targets, exact mapping
keys/aliases, optional-property absence, original-direct recovery and byte-exact
private checkpoints. Legacy labels become explicit inheritance; unresolved enabled
targets stay errors. No shared key-destination selector retargets another imported
account. Companion Start requires ready schema 2; standalone schema-1 behavior is
unchanged. See the [synthetic schema-2 example](../examples/router.accounts.example.json).

Native creation can succeed before linking the configuration fails. Preserve
`account-setup.json`, checkpoints and `.activation.lock`; **Check operation outcome**
reconciles exact identity and saved result without reading the secret. Never
recreate the item or assume cancellation undid creation. Uncertain helpers block
writes/dismissal until they exit and fresh evidence reconciles the outcome.
Stale locks are not automatically removed, adopted or used to signal a PID.
Validated original-direct recovery remains available; unsafe core/recovery evidence
still blocks. Connection editing/deletion remains deferred.

The [operating guide](../docs/operating-guide.md#account-and-default-setup) gives the
full workflow and [isolated repeat procedure](../docs/operating-guide.md#repeat-first-use-with-disposable-state).
The [earlier guided-setup validation](../docs/validation/companion-guided-account-setup.md)
distinguishes actual native Security/reader evidence from controlled failures and
records passing native/package verification, the separate native Save evidence
boundaries and the pending final whole-branch review.

## Native core verification

`npm run companion:test` builds the macOS Swift package and runs its XCTest
suite. Tests use private temporary directories and controlled fixture processes;
they do not select or modify real router/provider configuration or existing user
Keychain items. Guided integration uses positively owned disposable native
Keychains and checks cleanup and default-Keychain preservation.

The `CompanionCore` library contains the wire types, `PrivateStore`, and the
main-actor `ProcessBackend`. The `CodexProjectRouter` executable adds the native
menu-bar item and controls window on macOS 14 or newer (Apple silicon).
`ProcessBackend(resourcesURL:nodeExecutable:)` expects a resource directory with
`src/companion-cli.js`, `src/managed-serve.js` and `src/cli.js`; packaging must
include their production modules and dependencies. Paths containing spaces are passed as individual
arguments to `Process`, never interpreted by a shell.

Runtime discovery validates an explicit/saved executable first, then
`/opt/homebrew/bin/node`, `/usr/local/bin/node`, `/usr/bin/node`, and versioned
Node 24 installations under `~/.nvm/versions/node/`. It never searches the GUI
`PATH` or reads a shell profile. Commands pass `--use-system-ca`; their environment
contains only ordinary identity, locale and temporary-directory variables.
`NODE_OPTIONS`, `NODE_PATH`, dynamic-loader variables and unrelated secret-bearing
environment variables are excluded.

Read-only requests have a five-second deadline. One-shot stdout is limited to
1 MiB and stderr to 16 KiB; error messages never contain raw child output.
Timeout, cancellation, overflow, invalid responses or unsuccessful exit after a
provider operation begins leave its outcome uncertain. A live mutation keeps
draining and is never killed or retried automatically. Further writes remain
blocked until it exits and a fresh matching inspection reconciles the context.

A managed router start retains the actual child `Process`, a session-local UUID
and persistent stdin/stdout pipes. It requires a matching Ready Off protocol frame
and matching local HTTP readiness within the five-second startup deadline. If the
child is still live after that interval, the caller receives its retained handle and
must inspect fresh readiness rather than assume startup succeeded. Stopping
accepts only that exact currently live handle. Its result distinguishes child
exit from the loopback port being empty, occupied or unknown. An occupied port
can belong to another listener, which is never adopted or signalled.

The app supplies `~/.codex-project-router/companion/` as the production private
store directory. It must be owned by the current user with mode 0700; `state.json`
and `instance.lock` must be regular, singly linked, owner-only mode-0600 files.
Symlinks, foreign ownership, unsafe modes, corrupt/unknown journal fields and
unsupported schemas fail visibly. State is atomically replaced and synced;
existing unsafe evidence is preserved. The schema stores only selected paths
and optional recovery context/phase, never process IDs, process ownership,
configuration copies, destinations, credential references or authentication
commands. The nonblocking advisory instance lock is held until explicit release
or store lifetime ends; its descriptor is closed on exec and kernel-released on
process exit. Existing router activation locks are untouched. If initialization
fails on corrupt or unsafe private state before this instance can launch a child
or helper, operational controls remain disabled and normal Quit is available.
Quit preserves that evidence; it does not repair the store or confirm recovery.

## Controller state and recovery

`RouterController` is a main-actor observable coordinator over `CompanionBackend`
and `PrivateStore`. Construct it with the normal Codex home for catalog browsing.
It acquires the instance lock before loading or initializing state. A second
instance fails visibly and does not inspect, start, mutate or overwrite state.
Corrupt state is preserved and prevents fallback discovery. Without saved selection
or pending context, only an existing `config.json` beside the `companion/` private
store is discovered; a missing file leaves selection empty for setup and browsing.
No launch, selection, refresh or runtime discovery starts or activates a router.

The public presentation snapshot strips private revision metadata. Its disk state,
matching readiness, `ownedRouter`, and `desktopConfirmation` are independent facts.
The controller exposes `busy`, fixed safe `error` text, guarded control properties,
`lastStopOutcome`, `needsManualListenerCleanup`, and `quitRequested`. The app should
terminate only when `requestQuit()` returns with `quitRequested` true and
`canQuit` true. Closing a
window is not a Quit request and must leave the app/controller running.

| Event | Journal/recovery outcome | Desktop confirmation |
| --- | --- | --- |
| Before activation helper | Save `activation_attempt` for the exact context | Routed pending |
| Activation succeeds, including no change | Retain `routed_confirmation` | Routed pending |
| Before rollback helper | Save `restoring` for the retained context | Direct pending |
| Rollback succeeds, including no change after possible dependency | Retain `direct_confirmation` | Direct pending |
| Helper fails or is interrupted | Re-inspect; preserve its prior intent and context | Remains pending |
| Explicit routed-response confirmation | Fresh same-context router/record/readiness plus live owned child required | User-confirmed routed |
| Explicit direct-response confirmation | Fresh same-context direct disk/record evidence; clear pending only after saving | User-confirmed direct |
| Relaunch with pending recovery | Pending context wins over normal discovery; all old listeners are unowned | Unknown |
| Relevant revision change, unexpected exit or readiness loss | Invalidate confirmation; keep conservative recovery | Pending; a later healthy poll cannot confirm |

A no-change rollback in a proven direct session with no activation attempt/imported
dependency preserves the start-only safe-stop exception after fresh reconciliation.
Any uncertainty or possible dependency retains the confirmation requirement.
Runtime replacement is allowed during recovery without changing the bound context
or owned child. Configuration selection stays locked while an owned child or
pending/imported recovery depends on it. Mapping-only edits invalidate confirmation
but cannot retarget rollback; a changed home/provider/port blocks recovery until
the recorded context is restored. The activation/rollback helper rechecks the
retained context against its own loaded configuration before creating a mutation
lock or writing provider/recovery state. Replacement contents or a retargeted
configuration symlink that changes that context fail with `ACTIVATION_CONFLICT`.
Independently readable catalogs remain available even when provider/record
compatibility fails.

Mutating actions reject conflicting re-entry. Refresh calls coalesce; every async
inspection carries both a context generation and request sequence. Older polls or
action inspections cannot replace newer evidence or authorize a confirmation.
A shared inspection gate serializes action-time checks with background refresh;
a waiting action performs its own fresh inspection after earlier work finishes.
Refresh requests coalesce instead of adding an unbounded queue.
`CompanionBackend.mutationRequiresReconciliation` is an explicit protocol
requirement. `ProcessBackend` reports its writing-child or reconciliation gate;
confirmation, stop and Quit cannot bypass it with apparently-direct disk evidence.
Only its post-exit fresh reconciliation permits later controls. The controller
never retries or terminates an uncertain helper.

After activation/imported dependency, stopping an owned listener requires current
direct settings and an explicit manual restart/working-direct-response
confirmation. The exception is a
child started during a proven direct session with no later possible dependency.
Stop signals only the exact retained handle and awaits both exit and the backend's
independent port result. Failed exit retains ownership and blocks Quit. Verified
requested exit consumes the old readiness observation; an expected teardown poll
does not reopen completed recovery. Occupied and unknown port results remain
visible separately, and neither is reported as an empty port.

On relaunch or after an occupied-port result, no PID or readiness response grants
ownership. After direct confirmation the desktop recovery obligation can clear,
but any remaining listener needs manual cleanup. For the recorded port, inspect
`lsof -nP -iTCP:<recorded-port> -sTCP:LISTEN`, independently verify the executable
and its origin, then stop that verified listener yourself. If its origin cannot
be verified, retain it and investigate locally. The companion never adopts or
signals it. Preserve activation evidence when recovery fails; do not force a URL
replacement, remove activation locks automatically, or reset desktop settings.

Controller tests use temporary private journals, synthetic Process handles and
held inspection/helper/exit boundaries. They never read operational configuration,
retrieve credentials, contact destinations or control the real Codex desktop.

## Build and run the native app

Install the existing pinned production dependency with `npm ci` if needed, and
use an installed Node 24 plus the Swift/macOS toolchain on Apple silicon:

```sh
npm run companion:test
npm run companion:build
npm test
npm run companion:package-test
open "dist/Codex Project Router.app"
```

`companion:build` runs `swift build --package-path companion -c release --product
CodexProjectRouter` and `swift build --package-path companion -c release
--show-bin-path`, then assembles and ad-hoc signs the ignored local app. This is a
local build, without distribution notarization or an installer. Move the entire
app wherever convenient, including a path with spaces. The canonical local
output is `dist/Codex Project Router.app`; open that copy after rebuilding.
Quit an in-use copy through its normal guarded Quit flow before replacing its
bundle. Closing controls alone leaves the companion running.

Current macOS uses the compiled native icon catalog; an ICNS fallback is also
bundled, with macOS 14.0 retained as the deployment minimum. Ordinary builds copy
the committed icon resources. To change them, follow the
[branding generation instructions](../assets/branding/README.md).

The app loads its router only
from `Contents/Resources/router`; no checkout location or selected Node path is
embedded. The explicit resource allowlist contains the router ESM manifest and
production source modules plus the installed pinned `smol-toml` manifest, `dist`
and license. Node, tests, real configuration, Git data and private state are not
bundled. Rebuild after changing router source or dependencies.

VoiceOver listening is a separately arranged human check. Routine commands above
never enable it or require a listener. Packaged AX label/action inspection is
excluded from normal discovery and available only through the explicit
`npm run companion:manual-ui-check` profile; on the validation Mac it needs an
unlocked session with VoiceOver enabled. Do not attach it to builds, commits,
pushes or releases. The former listening fixture is preserved as non-discovered
reference text in [ManualChecks](ManualChecks/README.md). Native keyboard, focus,
selectable text and contrast regressions remain unattended checks.

`companion:package-test` requires the already-built app and fails if it is absent.
It relocates a copy, checks metadata/arm64/signature/resources, and uses the
selected absolute real Node 24 path under a minimal GUI-like `PATH`. Its private
synthetic configuration exercises inspection, managed Ready Off, persistent
get/set On/Off and activation/rollback. It verifies the same child owns the listener,
the health fingerprint and provider/router bytes remain unchanged across mode
changes, and a local HTTPS destination receives zero connections. A standalone
`serve` compatibility check remains. Those ordinary controls retrieve no credentials
and perform no desktop restart.
It also checks rejection of files inside a synthetic Git checkout and app bundle.
The same three tests also cover schema-2 first creation, explicit default/incoming
completion, schema-1 import/checkpoints and schema-1 standalone compatibility.
A separately compiled test-only Swift harness exercises production KeychainStore
metadata/create against a positively owned disposable Keychain, rejects duplicate
creation and compares the bundled reader result in child memory. Only paths and
references cross arguments; only fixed pass/fail markers leave the comparison.
Cleanup validates ownership, removes only its own current search-list entry and
deletes the owned scratch Keychain without changing the default. This proves the
native core/fixed-reader path; the harness ACL identity differs from the packaged
app identity, so actual app consent remains manual evidence.
An additional macOS Seatbelt check denies checkout reads (including symlink
access), launches the relocated native executable, proves its visible window and
synthetic private-store lock, and separately exercises bundled controls under the
same confinement. It requires a logged-in GUI session, `sandbox-exec` and the Swift
toolchain. `CFFIXED_USER_HOME` isolates Foundation's native store; the test verifies
that isolation rather than assuming `HOME` is sufficient. It guards real private
configuration locations and allows outbound network access only to loopback.
Ordinary `npm test` explicitly skips the two artifact integration tests when an
app has not yet been built. Final package acceptance requires a current build and
zero skipped package tests; rebuild when executable resources change.

Both relocated fixtures also exercise bundled stopped assignment Save, checkpoint
comparison, next Start Off, and owned live assign/switch/remove. They check saved
and running revision/identity coherence, applied health fingerprint, exact listener
ownership, explicit named-default versus inheritance, retained account/default/
incoming settings and existing bindings, unchanged provider/recovery bytes and zero
destination connections. The source-denied fixture performs these operations under
the same Seatbelt policy. Exactly three package cases remain; native Keychain,
branding, strict signature and source/resource confinement checks are retained.

The controls window opens at launch, showing the navy app icon in the Dock and
making the companion available through **⌘Tab**. It starts with an 800×820-point
content area and a 760×680-point window minimum where the display accommodates
them. Navigation keeps the user's window size; manual resizing remains available.
Sparse browse content starts near the top, and long lists or smaller windows
scroll without hiding required actions permanently. Minimizing the window or hiding
the app keeps that presence. An allowed close returns the running app to the
menu bar; **Open Project Router…** restores the same window and Dock presence. A close
refused during account setup keeps both available. The menu-bar item stays
available throughout. Pinned and recent Dock items follow macOS preferences.
Dock **Quit** enters the same guarded termination flow as other Quit requests;
closing controls leaves the controller and owned listener running.
First launch discovers only an existing normal private router configuration, or
allows selecting an existing file through a native panel. Configuration and Node
selection, launch and refresh never start or activate the router. Welcome offers
creation, opening a saved setup and the optional save location; **Browse projects**
remains on the unfinished-setup resume screen, and ready setups use **Projects**.
Browsing an unfinished setup remains read-only. Select
an installed Node 24 executable if automatic discovery fails; the GUI does not
inherit an nvm shell setup. The runtime is selected, not installed; explicit account
setup can create
a private configuration after preview and confirmation.

The focused window leads with project-routing state, the configured default
account and searchable project overrides. Setup, operational facts, activation and
recovery are available in disclosures. It shows exact selected local paths, mode,
on-disk provider state, matching readiness, session ownership and manual desktop
confirmation separately. In inspected account mode, secondary guidance beside
the default explains that chats outside projects, model lists and permitted
automatic titles use the original Codex connection. This policy text does not
prove readiness, which child version is running, or an upstream response; no
original endpoint or credential is displayed there.
Provider errors do not hide a readable project catalog. Search filters local names
and aliases without changing assignments or mappings; stale mapping-only projects
and missing route targets are visibly marked. An unavailable catalog is displayed
as unavailable without presenting older rows as fresh. Inspection runs immediately,
every two seconds with controls visible and every five seconds while hidden;
manual refresh and action-time checks use the controller's coalescing and fresh
context validation.

Activation asks for provider-wide confirmation: every chat using that provider
can be affected. In schema-2 managed mode, an identified project without an override inherits
the explicitly configured default account; unresolved or ambiguous identities can block.
Restart Codex and send a request yourself, then use the separately labeled routed or direct
response confirmation button. Health does not establish desktop-loaded settings,
gateway/key acceptance, billing attribution or stream completeness. After possible
routed use, keep an owned listener running until direct restoration and a working
direct response have been confirmed. Closing the window leaves the app and any
owned listener running. Quit (including keyboard/application termination) always
requests a fresh guarded check. An idle app with no owned listener may exit
without a Codex restart or model prompt when that check verifies matching Direct
settings, clean recovery evidence and a valid, matching durable pending journal.
This exit preserves the pending journal and does not confirm that Codex has
reloaded its settings or produced a working direct response. On relaunch the
retained check remains pending/unknown, and no router starts automatically.
Uncertain operations, unavailable or changed context, and missing, unsafe,
unreadable or inconsistent saved recovery information deny this added permission.
Owned-listener shutdown retains the existing restart/working-response safeguards.
Controls distinguish the pending check from conditional idle exit permission;
only Quit verifies the saved evidence for that exit.

A denied Quit presents the native **Cannot quit yet** alert with fixed
reason-specific text. For example, pending direct confirmation with an owned
router reads: “Codex may still need the router. Check the direct connection before
quitting.” An unavailable status or recovery record instead reads: “The app
cannot check that quitting is safe. Review its status and recovery instructions.”
**Show steps to quit** (Return) reveals and raises the existing controls window,
including when closed or minimized. After the ordinary state refresh completes,
it brings the relevant existing controls into view, outlines the target and places
semibold guidance beside it. The guidance text receives keyboard/accessibility
focus; it does not invoke the highlighted control or make it a default action.
Recovery uses the same main-window navigation; there is no separate steps window.

The destination follows current evidence after refresh, rather than the earlier
alert alone: an operation points to status and **Refresh**; recovery points to
**Restore original connection**; an owned router awaiting a direct response points to the
existing direct-response confirmation; unavailable evidence expands the existing
manual-recovery instructions when available, otherwise pointing to Setup/status.
If safe Stop or normal Quit has become available, guidance explains that result
and asks for another explicit Quit. Disabled actions fall back to status/recovery
instructions. An idle Direct app with no owned router is asked to choose Quit
again for a fresh saved-evidence check, without a restart or response prerequisite.
An owned router may still require restoring Direct, restarting Codex and verifying
a working direct response before confirmation and a subsequent Quit.

Guidance updates when evidence changes. Ordinary polling does not repeat the
scroll/focus request; choosing **Show steps to quit** again navigates again even
to the same target. Guidance is discarded when Controls closes, so ordinary
close/reopen has no stale emphasis. The menu-bar **Open Project Router…** action retains
its ordinary behavior. **Keep Running**, Escape, abort and cancel dismiss the
alert without navigation, changing window visibility or retrying Quit. Closing
Controls still leaves the companion running.

Showing guidance neither grants exit permission nor confirms recovery, restores
settings, starts/stops a listener or clears saved recovery. The user must perform
any required operation and request Quit explicitly again. Repeated Quit requests
during cleanup, the alert or its guidance refresh do not queue another attempt or
dialog. Dismissal never retries Quit, even if the state became safe while the
alert was visible.
Successful guarded Quit, including the existing safe initialization-failure and
second-instance exceptions, exits without showing this alert. These messages do
not diagnose or fix why a prior confirmation might reopen.
The previously deferred **Show steps to quit** wording and targeted existing-control
guidance are delivered in this follow-up. Actual verification evidence and pending
native/review items are recorded in
[`docs/validation/companion-quit-guidance.md`](../docs/validation/companion-quit-guidance.md).
Broader terminology/layout changes and a dedicated steps panel remain deferred.

An occupied or unknown port after owned-child exit remains distinct from
matching readiness. External listeners are never adopted or signalled.

Real native launch/menu/window appearance, first-launch behavior, selection panels,
close/reopen, setup errors, catalog refresh, sizing and legibility require a manual
macOS observation after the automated package checks. Automated fixture coverage
does not claim those observations or live operational acceptance. Preserve actual
provider/router settings during a UI-only package check.

The companion includes named-account setup, add-only Keychain creation, explicit
default selection and project assignment editing. It has no project hiding,
account editing or deletion, startup automation, bundled Node, automatic Codex
restart, automatic prompts, or improved gateway/billing attribution. Later
increments require their own scope and approval.

## Organized project list

Account-mode browsing now groups projects as **Needs attention**, **Assigned connections**,
**Default connection**, then **No active chats (N)**. Empty sections are omitted.
**Connections chosen for individual projects.** explains Assigned connections; an explicit
selection of the current default remains custom. Inheritance says **Uses default**
and keeps the default name at section level. Off preserves groups and saved policy.
Unclassifiable policy takes precedence over inactive placement. Legacy/no-config
browsing keeps its flat fallback.

**Projects with no chats or only archived chats.** explains the initially collapsed
inactive section. Active means unarchived, not recent or running. Unknown chat
status stays neutral and visible in the known account group. Deleted chats can
leave membership references behind and therefore remain unknown. The observer
supports only the narrow checkpoint/source profile in the
[operating guide](../docs/operating-guide.md#project-list-organization); unsupported,
migrated, unavailable or contradictory evidence never proves an empty project.
Read-only WAL observation preserves application-store bytes but SQLite may create
or update an SHM coordination sidecar. No transcript scan or metadata repair occurs.

Compact rows wrap long names and retain Edit/Details. Technical identity, aliases
and matching state move into Details; actionable warnings remain visible. Collapsed
problems have named Edit/Details previews; expanded rows replace previews without
adding to counts. Search covers names, IDs, aliases and applicable saved account
names across every section, temporarily opens matching inactive rows and shows
matches of total. Clear search restores collapse. Hidden problems retain a global
warning; shared runtime/default notices survive empty results. Query/Details survive
refresh. Editing pins placement until dismissal while fresh warnings/authority
continue to update; saves/background refresh do not rebase drafts or close sheets.

Schema-2 catalog entries optionally add `chatActivity` with `state` equal to
`unarchived`, `no_active_chats` or `unknown`, plus a fixed safe `reason`. Observation
never grants mutation authority. Ready advertises `project_list_v1` alongside
`project_assignments_v1`; serialized `get_project_list` accepts up to eight unique
project UUIDs and an optional expected runtime snapshot. Replies bind context,
running revision/identity/fingerprint and mode, retained default ID/name and ordered
assignment summaries. Native aggregation uses one one-second deadline for all
pages and rejects mixed snapshots. Tokens never enter rendered view state.
The existing 16 KiB frame, 32 KiB buffer, five-second operation deadline and 2/5-second
visible/hidden refresh cadence are preserved. Reads perform no credential lookup,
upstream request, assignment publication or provider/configuration write.

Account labels and a coherent running summary cannot establish routing acceptance.
See the [validation record](../docs/validation/project-list-organization.md) for actual
synthetic/native/package evidence and unobserved live behavior. Manual hiding and
later roadmap work remain outside this increment.

## Managed project routing On/Off

Choose **Start router (routing Off)** explicitly after selecting a valid private
configuration and installed Node 24. Launch, selection, refresh and relaunch never
start a router or restore a last-used On state. A failed or uncertain start is not
presented as confirmed Off. Each successful managed start begins Off and retains
its stdin/stdout control pipes for its lifetime.

For initial integration, activate the selected provider once to its stable
loopback URL, restart Codex manually, receive a working response and use the
separate routed-response confirmation. Activation affects every chat using that
provider. After this integration, **Turn project routing On** applies saved project
overrides and **Turn project routing Off** suspends them for subsequent requests
without a Codex restart or any provider URL rewrite. Saved overrides remain visible and unchanged while Off.
Saving a connection/default change requires the safe stop/save/explicit Start boundary
above. Assignment changes use the guarded flow below.

In companion-managed, ready schema-2 account routing, identified project requests
use their complete saved account destination/credential pair while On, or the
explicit default pair while Off or inheriting. Proven projectless responses and
compaction use the original Codex connection in both modes. Model lists and
already-eligible unassigned automatic titles use that original connection across
all chats, including project chats. The separate title option remains off unless
explicitly enabled; its strict matching, fresh absence proof and ordinary
project/projectless identity precedence remain required.

The original connection pairs the preserved top-level `upstreamBaseUrl`, including
its full API prefix, with the exact accepted incoming Authorization value after
incoming authentication. It can differ from the companion default. Original paths
read no outgoing default/project item. Project paths retain their complete selected
URL/key pair, even if a selected URL happens to equal the original. Missing targets,
credential failures, original/selected upstream errors and redirects never trigger
an alternate route, retry, redirect following or request translation.

Projectless routing requires positive supported saved-state evidence and complete
relevant ancestry/session consistency checks; absence of a project assignment is
insufficient. A first message with unavailable or contradictory evidence blocks.
The [bounded native/live acceptance record](../docs/validation/projectless-chat-compatibility.md)
records fresh/reopened replies, transport limits, the separately proven guarded
routed-response confirmation and exact recovery. Sequential specification and
quality final reviews passed with no findings. Standalone schema-1/schema-2 and managed
schema-1 retain their historical behavior; no schema, migration, selector or policy
switch is added.

To update an existing installation, restore Direct for the retained context,
manually restart Codex and confirm a working direct response, then use guarded
Stop/Quit and verify the exact owned app/router have exited before replacing the
bundle. Rebuild and relaunch explicitly, Start in Off, and activate/restart/confirm
again if integrating the provider. Keep private checkpoints and preserve unrelated
settings and optional-property absence. There is no general configuration reload;
ordinary mode/assignment changes retain their existing live boundaries. See the
[operating sequence](../docs/operating-guide.md#original-connection-and-projectless-chats).

The retained schema-1 engine uses top-level `upstreamBaseUrl` and the
existing incoming authorization, verified against a fresh `globalCredential` read.
On selects an explicit project's complete destination/credential pair; an identified
project without a saved alias inherits that global pair. Off uses that global pair
for admitted requests and performs no project-credential lookup, even for a saved
override whose item is unavailable. It does not bypass project identity validation,
request admission or global authentication. A selected override with a missing
target or failed credential blocks; there is no fallback to the global pair.
Strict loading rejects supplied malformed/incomplete targets even Off and still
rejects obsolete `routeCredentials`. Legacy configuration uses the caller's
credential and has no separate account selection; standalone `serve` retains its
historical behavior and has no managed mode channel.

Each HTTP request captures mode and its immutable configured assignment snapshot
before authentication or any other asynchronous lookup. A later mode
change affects later requests, while active streams retain their initial selection.
Project membership is resolved from fresh supported saved state after incoming
authentication; receipt-time configuration/mode capture is not a membership snapshot.
Later coherent project/projectless movement affects the next request, while
contradictory transition evidence blocks.
No request is retried or migrated to make a switch appear successful. Gateways'
model, payload, continuation and cross-account errors remain errors.

The owned child uses bundled `managed-serve.js --config <canonical-absolute-path>
--session <UUID>` through Node 24 with `--use-system-ca`. Its newline-delimited JSON
control channel accepts schema 1 `get_mode` and absolute `set_mode` commands
with matching session/request UUIDs; a set includes `mode: "on"` or `"off"`. Ready
reports Off and the exact configuration context. Applied-mode acknowledgements
carry their request ID. No credential crosses this pipe and no HTTP mutation
endpoint exists. Protocol stdout and diagnostics stderr remain separate; commands
do not read Keychain, run authentication helpers or preflight destinations.

Control timeout, malformed output, pipe loss or cancellation cannot establish a
mode change. The app shows Uncertain or Unavailable and disables further writes.
A fresh matching read can reconcile the mode when the channel remains usable. No mutation is
automatically retried. Channel loss leaves the HTTP listener running at its last
applied mode and preserves ownership/recovery obligations. An external listener
has no owned control channel and cannot be adopted or toggled.

Mode-only acknowledgements and reconciliation do not alter configuration
fingerprint, provider URL, activation record or the restart/response-confirmation
obligation. Readiness and a mode acknowledgement prove neither what the desktop
loaded nor account acceptance, billing attribution or stream completeness. The
manual desktop confirmation remains independent.

Off still depends on the listener; it is not direct bypass or permission to stop.
To recover, use **Restore original connection** for the retained activation context, restart
Codex, receive and explicitly confirm a working direct response, then stop the
exact owned child when the guarded controls permit. Quit uses the same existing
recovery authority and retains the proven-direct start-only exception described
above. Custom `codexHome`, provider, config path and port remain bound to the
selected/retained context; changing them does not retarget pending recovery.
For unowned/external listeners, use the manual origin/port verification above.

The implementation includes account creation/import, explicit default selection
and project assignment editing; account editing/deletion, automatic startup,
automatic Codex restart, fallback and automatic prompts remain deferred. The [current account setup
validation record](../docs/validation/companion-account-default-setup.md) separates
automated evidence from native/live acceptance. Prior reports are historical evidence only.

## Project assignment editing

Open one project's editor to choose an existing account or **Use default**.
**Save and apply** saves and publishes to the exact owned supported child;
**Save** persists only when safely stopped and Direct with an independently empty
selected port and no unresolved recovery/mutation. Valid ready schema 2, fresh
catalog/source authority and a working owned channel are required for live writes.
An external listener or unsupported/unavailable channel stays browse-only. Off
alone never grants stopped-save authority. Each new explicit Start loads the
actual saved assignments in Off. Incomplete setup shows account-setup actions and
an explicit warning before Start; assignment Save remains disabled until setup is
ready, without presenting unavailable evidence as a saved/running conflict.

The named default remains an explicit override when selected by name. Use default
removes the exact mapping. Legacy inheritance remains distinct until changed;
unresolved targets require an explicit repair choice. A configured-only project
remains editable by its exact saved ID with a warning when discovery is otherwise
healthy. Invalid, conflicting or unreadable identity cannot grant editing.

Saved and running summaries use their respective snapshots. Off suspends saved
overrides; On alone cannot prove a saved assignment is applied. Missing proof says
**Running assignment unconfirmed**. Account display names in running summaries
come from the retained runtime, even after external saved-account edits. Technical
aliases remain in each project’s Details; private comparison tokens are never rendered there.
Opening or explicit Refresh loads an editor baseline; background refresh cannot
silently rebase it. Save leaves the editor open for inspection. Rejection preserves
the unsaved choice. Sheet dismissal cannot cancel, retry or settle the
controller-owned mutation.

For ready schema-2 configurations, the schema-1 ready frame advertises
`project_assignments_v1`.
Its bounded serialized `get_assignment`/`set_assignment` commands share existing
owned pipes and five-second native deadline; legacy ready frames retain mode
control only. Stopped `assignment_state`/`assignment_commit` helpers share the
guarded writer without accepting caller-supplied running authority. Comparison
tokens bind context, source identity/revision, catalog and running snapshot; they
stay private. No full maps, endpoint/item pairs or credentials cross this channel.

Publication preserves On/Off. HTTP requests capture mode and immutable assignment
configuration at receipt before authentication or any other await; accepted
changes affect subsequent requests without an ordinary Codex restart. Account,
default, credential and provider settings are not reloaded. Shared bindings are
never retargeted or garbage-collected. The shared lease and final source/artifact
checks coordinate participating writers, with no atomic multi-file snapshot or
filesystem compare-and-swap guarantee against external editors ignoring the lock.

Lost acknowledgements and post-write uncertainty are neither success nor rollback.
Never automatically retry or send a second command to finish applying. Fresh
serialized reads observe the exact operation and saved/running evidence;
uncertainty/divergence blocks assignment writes while preserving guarded Direct
recovery. A stopped read after the exact child/helper exits may settle persistence,
but cannot prove prior live application. No stale lock or unowned process is adopted.
Restore direct, manually restart Codex, confirm a working direct response and then
Stop under existing guards. An external equal-content provider rewrite can change
recovery metadata and reopen Direct confirmation; follow the renewed confirmation
guidance. No fallback, redirect or model-request retry is added.

The [assignment validation record](../docs/validation/companion-project-assignment-editing.md)
separates automated results, bounded human native/live observations and exact
recovery/cleanup from the completed final whole-branch gate and scoped follow-up.
Readiness and configured labels do not prove gateway/account acceptance,
billing attribution or general cross-account continuation. Existing viewport and
off-screen Tab observations remain; broader UI simplification is deferred.
