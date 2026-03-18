#!/bin/bash
# =============================================================================
# generate-keystore.sh
# Generates the PKCS12 KeyStore and exports/imports TrustStore
# as shown in the TallerAllSecureAppSpring tutorial.
# =============================================================================

set -e

KEYSTORE_DIR="src/main/resources/keystore"
KEYSTORES_DIR="keystores"

mkdir -p "$KEYSTORE_DIR"
mkdir -p "$KEYSTORES_DIR"

echo "============================================"
echo " Step 1: Generate RSA key pair + certificate"
echo "============================================"
echo "(When prompted for 'first and last name', enter: localhost)"
echo ""

keytool -genkeypair \
  -alias ecikeypair \
  -keyalg RSA \
  -keysize 2048 \
  -storetype PKCS12 \
  -keystore "$KEYSTORE_DIR/ecikeystore.p12" \
  -validity 3650

echo ""
echo "============================================"
echo " Step 2: Export certificate to .cer file"
echo "============================================"

keytool -export \
  -keystore "$KEYSTORE_DIR/ecikeystore.p12" \
  -alias ecikeypair \
  -file "$KEYSTORES_DIR/ecicert.cer"

echo ""
echo "============================================"
echo " Step 3: Import certificate into TrustStore"
echo "============================================"

keytool -import \
  -file "$KEYSTORES_DIR/ecicert.cer" \
  -alias firstCA \
  -keystore "$KEYSTORES_DIR/myTrustStore"

echo ""
echo "============================================"
echo " Done! Files generated:"
echo "   $KEYSTORE_DIR/ecikeystore.p12  (KeyStore for Spring Boot)"
echo "   $KEYSTORES_DIR/ecicert.cer     (Exported certificate)"
echo "   $KEYSTORES_DIR/myTrustStore    (TrustStore for SecureUrlReader)"
echo "============================================"
