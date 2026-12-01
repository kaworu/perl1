FROM alpine:3.24.4 AS builder

RUN apk add build-base byacc
COPY . /build
WORKDIR /build
RUN patch -p1 < alpine-3.12.patch
RUN make depend
# gcc on alpine 3.24 defaults to C23, which errors out on this 1988 K&R C
# codebase's unprototyped calls and bare function declarations; these flags
# restore gcc's older, permissive C defaults without touching the sources.
RUN make all perl.man CFLAGS="-static -no-pie -std=gnu17 -Wno-implicit-function-declaration -Wno-implicit-int -Wno-return-mismatch -Wno-incompatible-pointer-types"

FROM alpine:3.24.4 AS runner
LABEL org.opencontainers.image.source=https://github.com/kaworu/perl1

RUN apk add mandoc ucpp
COPY --from=builder /build/perl   /bin/perl
COPY --from=builder /build/perldb /bin/perldb
COPY --from=builder /build/perl.man /usr/share/man/man1/perl.1
COPY --from=builder /build/perldb.man /usr/share/man/man1/perldb.1
