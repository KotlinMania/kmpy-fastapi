#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
cli=${PYTHON_KOTLIN_ANTLR:-"$root/../python-kotlin-antlr/build/local-python-proof/python-kotlin-antlr.kexe"}
source_root="$root/tmp/fastapi-0.165.2/fastapi"
output_root="$root/src/common/commonMain/kotlin"
provenance_prefix="upstream-python: fastapi v0.165.2 fastapi-0.165.2/fastapi/"
modules=(
    __init__.py
    __main__.py
    _body_limit.py
    _compat/__init__.py
    _compat/shared.py
    _compat/v2.py
    _form_limits.py
    applications.py
    background.py
    cli.py
    concurrency.py
    datastructures.py
    dependencies/__init__.py
    dependencies/models.py
    dependencies/utils.py
    encoders.py
    exception_handlers.py
    exceptions.py
    logger.py
    middleware/__init__.py
    middleware/asyncexitstack.py
    middleware/cors.py
    middleware/gzip.py
    middleware/httpsredirect.py
    middleware/trustedhost.py
    middleware/wsgi.py
    openapi/__init__.py
    openapi/constants.py
    openapi/docs.py
    openapi/models.py
    openapi/utils.py
    param_functions.py
    params.py
    requests.py
    responses.py
    routing.py
    security/__init__.py
    security/api_key.py
    security/base.py
    security/http.py
    security/oauth2.py
    security/open_id_connect_url.py
    security/utils.py
    sse.py
    staticfiles.py
    telemetry/__init__.py
    telemetry/_api.py
    telemetry/_asgi.py
    telemetry/_runtime.py
    templating.py
    testclient.py
    types.py
    utils.py
    websockets.py
)
module=
check=false
while (($#)); do
    case $1 in
        --check) check=true; shift ;;
        --module)
            if [[ -z ${2:-} ]]; then
                echo 'Usage: regenerate-python.sh [--check] [--module <Python module>]' >&2
                exit 2
            fi
            found=false
            for m in "${modules[@]}"; do
                if [[ $m == "$2" ]]; then found=true; break; fi
            done
            $found || { echo "Unknown fastapi module: $2" >&2; exit 2; }
            module=$2; shift 2 ;;
        *) echo 'Usage: regenerate-python.sh [--check] [--module <Python module>]' >&2; exit 2 ;;
    esac
done
mkdir -p "$root/build"
scratch=$(mktemp -d "$root/build/regenerate-python.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
"$cli" plan-modules io.github.kotlinmania.fastapi "${modules[@]}" > "$scratch/layout"
selected_outputs=()
while IFS=$'\t' read -r input package output kind; do
    [[ "$kind" == source ]] || { echo "Stub emission is not supported: $input" >&2; exit 2; }
    mkdir -p "$scratch/${output%/*}"
    if [[ -z $module || $module == "$input" ]]; then
        selected_outputs+=("$input"$'\t'"$output")
    fi
done < "$scratch/layout"
(("${#selected_outputs[@]}" > 0))
"$cli" translate-batch \
    --package-prefix io.github.kotlinmania.fastapi \
    --source-root "$source_root" \
    --external-root "starlette:io.github.kotlinmania.starlette=$root/../kmpy-starlette/tmp/starlette-1.10.0/starlette" \
    --external-root "anyio:io.github.kotlinmania.anyio=$root/../kmpy-anyio/tmp/anyio-4.16.0/src/anyio" \
    --external-root "pydantic:io.github.kotlinmania.pydantic=$root/../kmpy-pydantic/tmp/pydantic-2.14.4/pydantic" \
    --external-root "typing_extensions:io.github.kotlinmania.typingextensions=$root/../kmpy-typing-extensions/tmp/typing_extensions-4.16.0/src" \
    --external-root "typing_inspection:io.github.kotlinmania.typinginspection=$root/../kmpy-typing-inspection/tmp/typing_inspection-0.4.5/src/typing_inspection" \
    --external-root "annotated_doc:io.github.kotlinmania.annotateddoc=$root/../kmpy-annotated-doc/tmp/annotated_doc-0.0.7/src/annotated_doc" \
    --external-root "opentelemetry:io.github.kotlinmania.opentelemetryapi=$root/../kmpy-opentelemetry-api/tmp/opentelemetry_api-1.46.1/src/opentelemetry" \
    --output-root "$scratch" \
    --provenance-prefix "$provenance_prefix" \
    "${modules[@]}"
for entry in "${selected_outputs[@]}"; do
    input=${entry%%$'\t'*}
    output=${entry#*$'\t'}
    dest="$output_root/$output"
    provenance="// $provenance_prefix$input"
    if [[ -e $dest || -L $dest ]]; then
        if [[ ! -f $dest || -L $dest ]] || [[ $(head -n 1 -- "$dest") != "$provenance" ]]; then
            echo "Refusing to replace a file without matching provenance: $dest" >&2
            exit 2
        fi
    fi
    if $check; then
        cmp "$scratch/$output" "$dest"
    else
        mkdir -p "$output_root/${output%/*}"
        mv -f -- "$scratch/$output" "$dest"
    fi
done
