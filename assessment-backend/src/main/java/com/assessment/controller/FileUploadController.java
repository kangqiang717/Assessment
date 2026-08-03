package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.util.FileStorageUtil;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import javax.servlet.http.HttpServletRequest;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;

@RestController
@RequestMapping("/api/files")
public class FileUploadController {

    private static final String FILE_PREFIX = "/api/files/";

    private final FileStorageUtil fileStorageUtil;

    public FileUploadController(FileStorageUtil fileStorageUtil) {
        this.fileStorageUtil = fileStorageUtil;
    }

    @PostMapping("/upload")
    public Result<Map<String, String>> upload(@RequestParam("file") MultipartFile file) throws Exception {
        String relative = fileStorageUtil.store(file, "editor");
        Map<String, String> data = new HashMap<>();
        data.put("url", "/api/files/" + relative);
        return Result.ok(data);
    }

    @GetMapping("/**")
    public ResponseEntity<Resource> getFile(HttpServletRequest request) throws Exception {
        String uri = request.getRequestURI();
        String contextPath = request.getContextPath() == null ? "" : request.getContextPath();
        String prefix = contextPath + FILE_PREFIX;
        if (!uri.startsWith(prefix)) {
            return ResponseEntity.notFound().build();
        }
        String relativePath = uri.substring(prefix.length());
        if (!StringUtils.hasText(relativePath) || relativePath.contains("..")) {
            return ResponseEntity.notFound().build();
        }
        return serve(fileStorageUtil.resolvePath(relativePath));
    }

    private ResponseEntity<Resource> serve(Path path) {
        if (!Files.exists(path)) {
            return ResponseEntity.notFound().build();
        }
        Resource resource = new FileSystemResource(path.toFile());
        String filename = path.getFileName().toString();
        String contentType = resolveContentType(path, filename);
        ResponseEntity.BodyBuilder builder = ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_TYPE, contentType);
        if (isInlinePreview(contentType, filename)) {
            builder.header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"" + filename + "\"");
        } else {
            builder.header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + filename + "\"");
        }
        return builder.body(resource);
    }

    private String resolveContentType(Path path, String filename) {
        try {
            String probed = Files.probeContentType(path);
            if (StringUtils.hasText(probed)) {
                return probed;
            }
        } catch (Exception ignored) {
        }
        String lower = filename.toLowerCase(Locale.ROOT);
        if (lower.endsWith(".pdf")) {
            return MediaType.APPLICATION_PDF_VALUE;
        }
        if (lower.endsWith(".doc")) {
            return "application/msword";
        }
        if (lower.endsWith(".docx")) {
            return "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
        }
        if (lower.endsWith(".xls")) {
            return "application/vnd.ms-excel";
        }
        if (lower.endsWith(".xlsx")) {
            return "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
        }
        if (lower.endsWith(".ppt")) {
            return "application/vnd.ms-powerpoint";
        }
        if (lower.endsWith(".pptx")) {
            return "application/vnd.openxmlformats-officedocument.presentationml.presentation";
        }
        if (lower.endsWith(".png")) {
            return MediaType.IMAGE_PNG_VALUE;
        }
        if (lower.endsWith(".jpg") || lower.endsWith(".jpeg")) {
            return MediaType.IMAGE_JPEG_VALUE;
        }
        if (lower.endsWith(".gif")) {
            return MediaType.IMAGE_GIF_VALUE;
        }
        if (lower.endsWith(".webp")) {
            return "image/webp";
        }
        return MediaType.APPLICATION_OCTET_STREAM_VALUE;
    }

    private boolean isInlinePreview(String contentType, String filename) {
        if (contentType != null && contentType.startsWith("image/")) {
            return true;
        }
        if (MediaType.APPLICATION_PDF_VALUE.equals(contentType)) {
            return true;
        }
        String lower = filename.toLowerCase(Locale.ROOT);
        return lower.endsWith(".pdf") || lower.matches(".*\\.(png|jpe?g|gif|webp|bmp|svg)$");
    }
}
