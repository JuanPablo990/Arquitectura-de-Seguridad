package com.example.secureweb;

import javax.net.ssl.*;
import java.io.*;
import java.net.URL;
import java.security.KeyStore;

/**
 * SecureUrlReader — demonstrates server-to-server TLS communication.
 * Loads a custom TrustStore so the JVM trusts self-signed certificates
 * from the other backend server (as shown in the workshop tutorial).
 */
public class SecureUrlReader {

    public static void main(String[] args) throws Exception {
        // Path to the truststore (relative to working directory)
        File trustStoreFile = new File("keystores/myTrustStore");
        char[] trustStorePassword = getTrustStorePassword();

        // Load the TrustStore
        KeyStore trustStore = KeyStore.getInstance(KeyStore.getDefaultType());
        trustStore.load(new FileInputStream(trustStoreFile), trustStorePassword);

        // Initialize TrustManagerFactory
        TrustManagerFactory tmf = TrustManagerFactory
                .getInstance(TrustManagerFactory.getDefaultAlgorithm());
        tmf.init(trustStore);

        // Set the default global SSLContext — all connections will use this TrustStore
        SSLContext sslContext = SSLContext.getInstance("TLS");
        sslContext.init(null, tmf.getTrustManagers(), null);
        SSLContext.setDefault(sslContext);

        System.out.println("Reading from secure server (self-signed cert):");
        readURL("https://localhost:5000/hello");
    }

    static void readURL(String url) throws Exception {
        URL dest = new URL(url);
        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(dest.openStream()))) {
            String line;
            while ((line = reader.readLine()) != null) {
                System.out.println(line);
            }
        }
    }

    /**
     * Reads the truststore password from environment variable (12-factor).
     */
    static char[] getTrustStorePassword() {
        String env = System.getenv("TRUST_STORE_PASSWORD");
        return (env != null ? env : "567890").toCharArray();
    }
}
