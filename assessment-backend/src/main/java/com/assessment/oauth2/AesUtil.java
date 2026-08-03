package com.assessment.oauth2;

import javax.crypto.BadPaddingException;
import javax.crypto.Cipher;
import javax.crypto.IllegalBlockSizeException;
import javax.crypto.NoSuchPaddingException;
import javax.crypto.spec.SecretKeySpec;
import java.io.UnsupportedEncodingException;
import java.security.InvalidKeyException;
import java.security.Key;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;

/**
 * AES decrypt for OAuth2 user info (same algorithm as igalaxy demo).
 */
public final class AesUtil {

    private static final String ENCODING = "UTF-8";
    private static final String SIGN_ALGORITHMS = "SHA1PRNG";

    private AesUtil() {
    }

    public static String decoder16(String hexStr, String password) throws UnsupportedEncodingException {
        byte[] bytes = parseHexStr2Byte(hexStr);
        if (bytes == null) {
            return null;
        }
        byte[] decrypt = decrypt(bytes, password);
        if (decrypt == null) {
            return null;
        }
        return new String(decrypt, ENCODING);
    }

    private static byte[] decrypt(byte[] content, String password) {
        try {
            javax.crypto.KeyGenerator kgen = javax.crypto.KeyGenerator.getInstance("AES");
            SecureRandom random = SecureRandom.getInstance(SIGN_ALGORITHMS);
            random.setSeed(password.getBytes(ENCODING));
            kgen.init(128, random);
            Key secretKey = kgen.generateKey();
            byte[] enCodeFormat = secretKey.getEncoded();
            SecretKeySpec key = new SecretKeySpec(enCodeFormat, "AES");
            Cipher cipher = Cipher.getInstance("AES");
            cipher.init(Cipher.DECRYPT_MODE, key);
            return cipher.doFinal(content);
        } catch (NoSuchAlgorithmException | NoSuchPaddingException | InvalidKeyException
                 | IllegalBlockSizeException | BadPaddingException | UnsupportedEncodingException e) {
            return null;
        }
    }

    private static byte[] parseHexStr2Byte(String hexStr) {
        if (hexStr == null || hexStr.length() < 2) {
            return null;
        }
        byte[] result = new byte[hexStr.length() / 2];
        for (int i = 0; i < hexStr.length() / 2; i++) {
            int high = Integer.parseInt(hexStr.substring(i * 2, i * 2 + 1), 16);
            int low = Integer.parseInt(hexStr.substring(i * 2 + 1, i * 2 + 2), 16);
            result[i] = (byte) (high * 16 + low);
        }
        return result;
    }
}
