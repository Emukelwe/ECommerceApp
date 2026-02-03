package com.ecommerce.util;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

public class PasswordUtil {
    
    // Generate SHA-256 hash
    public static String hashPassword(String password) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(password.getBytes());
            return bytesToHex(hash);
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("SHA-256 algorithm not found", e);
        }
    }
    
    // Verify password
    public static boolean verifyPassword(String password, String hashedPassword) {
        String newHash = hashPassword(password);
        return newHash.equals(hashedPassword);
    }
    
    // Convert byte array to hex string
    private static String bytesToHex(byte[] bytes) {
        StringBuilder hexString = new StringBuilder();
        for (byte b : bytes) {
            String hex = Integer.toHexString(0xff & b);
            if (hex.length() == 1) {
                hexString.append('0');
            }
            hexString.append(hex);
        }
        return hexString.toString();
    }
    
    // Test method
    public static void main(String[] args) {
        // Test the hashing
        System.out.println("Testing Password Hashing:");
        System.out.println("admin123: " + hashPassword("admin123"));
        System.out.println("user123: " + hashPassword("user123"));
        System.out.println("password: " + hashPassword("password"));
        
        // Test verification
        System.out.println("\nTesting Password Verification:");
        System.out.println("admin123 matches: " + verifyPassword("admin123", hashPassword("admin123")));
        System.out.println("wrong password matches: " + verifyPassword("wrong", hashPassword("admin123")));
    }
}