package com.mediflow.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.Part;
import java.io.*;
import java.nio.file.*;
import java.util.UUID;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * 파일 업로드 처리 유틸리티 (Jakarta EE 9)
 */
public final class FileUploadUtil {
    
    // 업로드 설정
    private static final String UPLOAD_BASE_DIR = "uploads";
    private static final String PROFILE_DIR = "profiles";
    private static final String ITEM_DIR = "items";
    private static final long MAX_FILE_SIZE = 5 * 1024 * 1024; // 5MB
    private static final String[] ALLOWED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".gif"};
    
    private FileUploadUtil() {
        throw new UnsupportedOperationException("Utility class");
    }
    
    /**
     * 프로필 이미지 업로드
     */
    public static String uploadProfileImage(HttpServletRequest request, Part filePart) throws IOException {
        return uploadFile(request, filePart, PROFILE_DIR, "profile");
    }
    
    /**
     * 물품 이미지 업로드
     */
    public static String uploadItemImage(HttpServletRequest request, Part filePart) throws IOException {
        return uploadFile(request, filePart, ITEM_DIR, "item");
    }
    
    /**
     * 파일 업로드 처리
     */
    private static String uploadFile(HttpServletRequest request, Part filePart, String subDir, String prefix) 
            throws IOException {
        
        if (filePart == null || filePart.getSize() == 0) {
            return null;
        }
        
        // 파일 크기 체크
        if (filePart.getSize() > MAX_FILE_SIZE) {
            throw new IOException("파일 크기가 너무 큽니다. 최대 5MB까지 업로드 가능합니다.");
        }
        
        // 파일명 및 확장자 체크
        String originalFileName = getFileName(filePart);
        if (originalFileName == null || originalFileName.isEmpty()) {
            throw new IOException("파일명이 올바르지 않습니다.");
        }
        
        String extension = getFileExtension(originalFileName);
        if (!isAllowedExtension(extension)) {
            throw new IOException("허용되지 않는 파일 형식입니다. (jpg, jpeg, png, gif만 가능)");
        }
        
        // 업로드 디렉토리 생성
        String webAppPath = request.getServletContext().getRealPath("");
        Path uploadPath = Paths.get(webAppPath, UPLOAD_BASE_DIR, subDir);
        
        if (!Files.exists(uploadPath)) {
            Files.createDirectories(uploadPath);
        }
        
        // 고유한 파일명 생성
        String timeStamp = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMdd_HHmmss"));
        String uniqueId = UUID.randomUUID().toString().substring(0, 8);
        String newFileName = prefix + "_" + timeStamp + "_" + uniqueId + extension;
        
        // 파일 저장
        Path filePath = uploadPath.resolve(newFileName);
        try (InputStream inputStream = filePart.getInputStream()) {
            Files.copy(inputStream, filePath, StandardCopyOption.REPLACE_EXISTING);
        }
        
        // 웹 경로 반환
        return UPLOAD_BASE_DIR + "/" + subDir + "/" + newFileName;
    }
    
    /**
     * 파일 삭제
     */
    public static boolean deleteFile(HttpServletRequest request, String filePath) {
        if (filePath == null || filePath.isEmpty()) {
            return false;
        }
        
        try {
            String webAppPath = request.getServletContext().getRealPath("");
            Path fullPath = Paths.get(webAppPath, filePath);
            
            return Files.deleteIfExists(fullPath);
        } catch (IOException e) {
            System.err.println("파일 삭제 실패: " + e.getMessage());
            return false;
        }
    }
    
    /**
     * 파일명 추출
     */
    private static String getFileName(Part part) {
        String contentDisposition = part.getHeader("content-disposition");
        if (contentDisposition != null) {
            for (String token : contentDisposition.split(";")) {
                if (token.trim().startsWith("filename")) {
                    return token.substring(token.indexOf('=') + 1).trim().replace("\"", "");
                }
            }
        }
        return null;
    }
    
    /**
     * 파일 확장자 추출
     */
    private static String getFileExtension(String fileName) {
        int lastDotIndex = fileName.lastIndexOf('.');
        return lastDotIndex > 0 ? fileName.substring(lastDotIndex).toLowerCase() : "";
    }
    
    /**
     * 허용된 확장자 체크
     */
    private static boolean isAllowedExtension(String extension) {
        for (String allowed : ALLOWED_EXTENSIONS) {
            if (allowed.equals(extension)) {
                return true;
            }
        }
        return false;
    }
    
    /**
     * 이미지 리사이징 (필요시 구현)
     */
    public static String resizeImage(String imagePath, int maxWidth, int maxHeight) {
        // TODO: 이미지 리사이징 로직 구현 (Java ImageIO 사용)
        return imagePath;
    }
}
