# Contributing to Clowd Mobile

## Pick an issue

- [Good first issues](https://github.com/local-llm-net/clowd-mobile/issues?q=is%3Aopen+is%3Aissue+label%3A%22good+first+issue%22) are small, focused changes.
- [Help wanted](https://github.com/local-llm-net/clowd-mobile/issues?q=is%3Aopen+is%3Aissue+label%3A%22help+wanted%22) includes platform and integration work.
- [Agent-ready issues](https://github.com/local-llm-net/clowd-mobile/issues?q=is%3Aopen+is%3Aissue+label%3Aagent-ready) include file pointers and acceptance criteria. Anyone can pick one up.

Check the comments for work in progress. Comment to claim the issue and mention your approach. Open a focused PR with `Closes #123` in the description. If you stop working on it, leave a short update so someone else can continue.

## Setup and checks

Fork and clone the repository. Use Flutter 3.47.5 to match [CI](.github/workflows/ci.yml). Run from the repository root:

```sh
flutter pub get
flutter analyze
flutter test
```

For a quick start, try `flutter test test/core/llm_client_test.dart`. The automated tests use fake servers and in-memory storage. No model, phone or desktop build is required. For manual checks, follow the [build and pairing instructions](README.md#build-and-run).

## Project layout

- `lib/core/api/` handles requests and streaming responses. `lib/core/net/` chooses a reachable route.
- `lib/features/pairing/` and `lib/features/servers/` handle discovery, pairing and server state.
- `lib/features/chat/` contains conversations, the model picker, speech and companion actions.
- `test/helpers.dart` provides the fake server and Riverpod overrides.

## Pull requests

Use short branch names such as `fix/chat-title` and imperative titles such as `fix: preserve emoji in chat titles`. Format changed Dart files with `dart format`. Add a regression test for fixes, update the README for behavior changes and include screenshots with synthetic data for UI work. State which platforms you tested.

Preserve ordinary chat on older hosts and mullama. Desktop actions require approval on the computer. Never retry an action automatically. Keep pairing credentials in the token store.

## Reporting issues

Use the [issue forms](https://github.com/local-llm-net/clowd-mobile/issues/new/choose) for mobile bugs, proposals, questions and device reports. For changes to the host API, link a separate [Clowd issue](https://github.com/local-llm-net/clowd/issues). For scoped work, use **Summary**, **Where to look**, **What done looks like** and **Getting started**. Include a focused test command or manual verification steps.

Keep tokens, QR codes, pairing links, addresses and personal content out of public reports. Report vulnerabilities privately through the [project security contact](SECURITY.md).
