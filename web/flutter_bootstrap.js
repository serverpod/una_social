{{flutter_js}}
{{flutter_build_config}}

// Flutter 3.50 leaves WebAssembly off in Safari; the versions that come after
// it turn it on (flutter/flutter#197741), and this file can go then. A Safari
// without the features it needs (before 26.2) still gets the JavaScript build.
_flutter.loader.load({
  config: { wasmAllowList: { webkit: true } },
});
