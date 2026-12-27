# liblzma headers for macOS

macOS ships `/usr/lib/liblzma.5.dylib` and the SDK has the matching `liblzma.tbd`, but no headers.
`include/` holds the unmodified API headers of [XZ Utils](https://github.com/tukaani-project/xz) 5.4.3
(`src/liblzma/api` at tag `v5.4.3`), the version current macOS releases report. They are in the public domain.

Only macOS builds with the `LZMASupport` trait use them. Other platforms use their system headers.
