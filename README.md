# kmpy-fastapi

Kotlin Multiplatform transliteration scaffold for [fastapi `v0.165.2`][upstream].

- **Upstream archive**: `fastapi-0.165.2.tar.gz`
- **SHA-256**: `ffafd88c235d7b710f37f4192ad1cb66ec893ca58dc4af7df7d40914ea703f16`
- **License**: `MIT`
- **Kotlin namespace**: `io.github.kotlinmania.fastapi`
- **Package source root**: `tmp/fastapi-0.165.2/fastapi/` (54 package `.py` modules)
- **Upstream source inventory (excl. tests/docs)**: 541 `.py`
- **Sibling `kmpy-*` dependencies**: `kmpy-starlette`, `kmpy-anyio`, `kmpy-pydantic`, `kmpy-typing-extensions`, `kmpy-typing-inspection`, `kmpy-annotated-doc`, `kmpy-opentelemetry-api`

## Transliteration & Verification

```sh
./scripts/regenerate-python.sh
./scripts/regenerate-python.sh --check
./gradlew test
./gradlew build
```

[upstream]: https://github.com/fastapi/fastapi
