# Licensing

The [MIT license](LICENSE) covers original Ridge contributions. Existing third-party works retain their own terms, including any copyright and attribution notices.

- [Apalache fixtures](corpus/LICENSE), [community examples](corpus/community/README.md), [examples](examples/LICENSE) and [standard modules](modules/NOTICE).
- [Z3](distribution/Z3-LICENSE), [browser solver](web/LICENSE.txt) and [sTLA+](web/STLA-LICENSE).
- The browser build emits dependency notices in `dist/notices.txt`. The [native build](distribution/build.sh) collects solver, compiler runtime and sTLA+ notices in the bundle.
- The [Quint adapter](quint/) uses the public [Quint parser and analyzer](https://github.com/informalsystems/quint) through the [browser frontend](web/quint/frontend.ts).
- The reference tools and upstream Raft specification used in experiments are downloaded separately.

Keep these materials and any upstream file headers when redistributing.
