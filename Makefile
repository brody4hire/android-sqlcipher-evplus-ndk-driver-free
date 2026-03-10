OUTPUT_JAR := android-sqlcipher-evplus-ndk-driver.jar

OPENSSL_VERSION = 3.5.5

OPENSSL_DOWNLOAD_URL = https://github.com/openssl/openssl/releases/download/openssl-$(OPENSSL_VERSION)/openssl-$(OPENSSL_VERSION).tar.gz

SQLCIPHER_VERSION = 4.13.0

SQLCIPHER_DOWNLOAD_URL = https://github.com/sqlcipher/sqlcipher/archive/refs/tags/v$(SQLCIPHER_VERSION).tar.gz

OPENSSL_MAIN_OPTIONS = no-stdio no-ui-console

OPENSSL_CRYPTO_OPTIONS = \
				no-argon2 \
				no-aria \
				no-bf \
				no-blake2 \
				no-camellia \
				no-cast \
				no-chacha \
				no-cmac \
				no-cmp \
				no-cms \
				no-comp \
				no-ct \
				no-deprecated \
				no-des \
				no-dgram \
				no-dh \
				no-dsa \
				no-dso \
				no-dtls \
				no-ec \
				no-ec2m \
				no-ecdh \
				no-ecdsa \
				no-ecx \
				no-fips \
				no-gost \
				no-idea \
				no-jitter \
				no-md2 \
				no-md4 \
				no-mdc2 \
				no-msan \
				no-poly1305 \
				no-psk \
				no-rc2 \
				no-rc4 \
				no-rc5 \
				no-rfc3779 \
				no-scrypt \
				no-whirlpool

all: ndkbuild

init:
	git submodule update --init

regen:
	java -cp gluegentools/antlr.jar:gluegentools/gluegen.jar com.jogamp.gluegen.GlueGen -I. -Ecom.jogamp.gluegen.JavaEmitter -CEVNDKDriver.cfg native/sqlc.h
	sed -i.orig 's/^import/\/\/import/' java/io/sqlc/EVNDKDriver.java
	sed -i.orig 's/ $$//g' native/EV*.c

ndkbuild:
	rm -rf lib libs *.jar
	javac -d .  java/io/sqlc/*.java
	ndk-build
	cp -r libs lib
	jar cf $(OUTPUT_JAR) io lib

openssl-$(OPENSSL_VERSION).tar.gz:
	curl -OL $(OPENSSL_DOWNLOAD_URL)

openssl-$(OPENSSL_VERSION): openssl-$(OPENSSL_VERSION).tar.gz
	tar xzf openssl-$(OPENSSL_VERSION).tar.gz

openssl-crypto-build-armeabi-v7a: openssl-$(OPENSSL_VERSION).tar.gz
	rm -rf openssl-crypto-build/armeabi-v7a
	mkdir -p openssl-crypto-build/armeabi-v7a
	cd openssl-crypto-build/armeabi-v7a && tar xzf ../../openssl-$(OPENSSL_VERSION).tar.gz
	cd openssl-crypto-build/armeabi-v7a/openssl-$(OPENSSL_VERSION) && ./Configure android-arm $(OPENSSL_MAIN_OPTIONS) $(OPENSSL_CRYPTO_OPTIONS)
	cd openssl-crypto-build/armeabi-v7a/openssl-$(OPENSSL_VERSION) && make build_generated
	cd openssl-crypto-build/armeabi-v7a/openssl-$(OPENSSL_VERSION) && make libcrypto.a

openssl-crypto-build-arm64-v8a: openssl-$(OPENSSL_VERSION).tar.gz
	rm -rf openssl-crypto-build/arm64-v8a
	mkdir -p openssl-crypto-build/arm64-v8a
	cd openssl-crypto-build/arm64-v8a && tar xzf ../../openssl-$(OPENSSL_VERSION).tar.gz
	cd openssl-crypto-build/arm64-v8a/openssl-$(OPENSSL_VERSION) && ./Configure android-arm64 $(OPENSSL_MAIN_OPTIONS) $(OPENSSL_CRYPTO_OPTIONS)
	cd openssl-crypto-build/arm64-v8a/openssl-$(OPENSSL_VERSION) && make build_generated
	cd openssl-crypto-build/arm64-v8a/openssl-$(OPENSSL_VERSION) && make libcrypto.a

openssl-crypto-build-x86: openssl-$(OPENSSL_VERSION).tar.gz
	rm -rf openssl-crypto-build/x86
	mkdir -p openssl-crypto-build/x86
	cd openssl-crypto-build/x86 && tar xzf ../../openssl-$(OPENSSL_VERSION).tar.gz
	cd openssl-crypto-build/x86/openssl-$(OPENSSL_VERSION) && ./Configure android-x86 $(OPENSSL_MAIN_OPTIONS) $(OPENSSL_CRYPTO_OPTIONS)
	cd openssl-crypto-build/x86/openssl-$(OPENSSL_VERSION) && make build_generated
	cd openssl-crypto-build/x86/openssl-$(OPENSSL_VERSION) && make libcrypto.a

openssl-crypto-build-x86_64: openssl-$(OPENSSL_VERSION).tar.gz
	rm -rf openssl-crypto-build/x86_64
	mkdir -p openssl-crypto-build/x86_64
	cd openssl-crypto-build/x86_64 && tar xzf ../../openssl-$(OPENSSL_VERSION).tar.gz
	# TODO: REMOVE no-asm IN FAVOR OF A BETTER SOLUTION
	cd openssl-crypto-build/x86_64/openssl-$(OPENSSL_VERSION) && ./Configure android-x86_64 $(OPENSSL_MAIN_OPTIONS) no-asm $(OPENSSL_CRYPTO_OPTIONS)
	cd openssl-crypto-build/x86_64/openssl-$(OPENSSL_VERSION) && make build_generated
	cd openssl-crypto-build/x86_64/openssl-$(OPENSSL_VERSION) && make libcrypto.a

openssl-crypto-build-all: openssl-crypto-build-armeabi-v7a openssl-crypto-build-arm64-v8a openssl-crypto-build-x86 openssl-crypto-build-x86_64

sqlcipher-source-download/v$(SQLCIPHER_VERSION).tar.gz:
	mkdir -p sqlcipher-source-download
	cd sqlcipher-source-download && curl -OL $(SQLCIPHER_DOWNLOAD_URL)

sqlcipher-source-build/sqlcipher-$(SQLCIPHER_VERSION)/sqlite3.c: sqlcipher-source-download/v$(SQLCIPHER_VERSION).tar.gz
	mkdir -p sqlcipher-source-build
	cd sqlcipher-source-build && tar xzf ../sqlcipher-source-download/v$(SQLCIPHER_VERSION).tar.gz
	cd sqlcipher-source-build/sqlcipher-$(SQLCIPHER_VERSION) && ./configure
	cd sqlcipher-source-build/sqlcipher-$(SQLCIPHER_VERSION) && make sqlite3.c

sqlcipher-source-build: sqlcipher-source-build/sqlcipher-$(SQLCIPHER_VERSION)/sqlite3.c

clean:
	rm -rf java/io/sqlc/*.orig native/*.orig io obj lib libs *.jar *.zip *.jar

buildclean: clean
	rm -rf openssl-crypto-build*
	rm -rf sqlcipher-source-build

distclean: buildclean
	rm -rf openssl-*
	rm -rf sqlcipher-*
