package com.assessment.util;

import com.assessment.common.BusinessException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Locale;
import java.util.UUID;

@Component
public class FileStorageUtil {

    @Value("${assessment.upload-dir:uploads}")
    private String uploadDir;

    public String store(MultipartFile file, String subDir) throws IOException {
        if (file == null || file.isEmpty()) {
            throw new BusinessException("请选择文件");
        }
        String original = file.getOriginalFilename();
        if (!StringUtils.hasText(original)) {
            original = "file";
        }
        String ext = "";
        int dot = original.lastIndexOf('.');
        if (dot > 0) {
            ext = original.substring(dot);
        }
        String storedName = UUID.randomUUID().toString().replace("-", "") + ext;
        Path dir = Paths.get(uploadDir, subDir).toAbsolutePath().normalize();
        Files.createDirectories(dir);
        Path target = dir.resolve(storedName);
        file.transferTo(target.toFile());
        return subDir + "/" + storedName;
    }

    public Path resolvePath(String relativePath) {
        return Paths.get(uploadDir, relativePath).toAbsolutePath().normalize();
    }

    /** 存库用短类型（扩展名），避免 Word/Excel 等 MIME 超长截断。 */
    public static String resolveStoredFileType(MultipartFile file) {
        String name = file != null ? file.getOriginalFilename() : null;
        if (StringUtils.hasText(name)) {
            int dot = name.lastIndexOf('.');
            if (dot > 0 && dot < name.length() - 1) {
                return name.substring(dot + 1).toLowerCase(Locale.ROOT);
            }
        }
        String contentType = file != null ? file.getContentType() : null;
        if (StringUtils.hasText(contentType) && contentType.length() <= 32) {
            return contentType;
        }
        return "bin";
    }
}
