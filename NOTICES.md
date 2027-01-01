# Components and redistribution checklist

- [QNAP QDK](https://github.com/qnap-dev/QDK/tree/7b038f7ad81304cc3a05792c338b01ab4e2e27f7), GPL-3 per debian/copyright. Dockerfile records the BusyBox short-read workaround. QDK generates installer scripts.
- [Duplicity](https://gitlab.com/duplicity/duplicity), GPL; see wheel COPYING and source for the specific version. Its Linux wheel includes native librsync; account separately for its LGPL obligations.
- [Python standalone](https://github.com/astral-sh/python-build-standalone/releases/tag/20261124), CPython 3.11.18 with third-party libraries including OpenSSL. Retain Python and bundled component notices.
- Python packages in deps.lock retain their upstream notices. The lock lists the selected wheel hashes, not a complete inventory of native libraries.

Before a public binary release, audit all bundled license texts and source/relinking obligations and supply corresponding sources, notices and build instructions as required. The source repository alone does not discharge those obligations. Do not publish a candidate if these checks are incomplete.
