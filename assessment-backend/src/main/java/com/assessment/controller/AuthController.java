package com.assessment.controller;

import com.assessment.common.Result;
import com.assessment.dto.AuthConfigResponse;
import com.assessment.dto.ChangePasswordRequest;
import com.assessment.dto.LoginRequest;
import com.assessment.dto.LoginResponse;
import com.assessment.dto.ProfileUpdateRequest;
import com.assessment.entity.SysUser;
import com.assessment.service.AuthService;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

import javax.validation.Valid;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/login")
    public Result<LoginResponse> login(@Valid @RequestBody LoginRequest request) {
        return Result.ok(authService.login(request));
    }

    @GetMapping("/config")
    public Result<AuthConfigResponse> config() {
        return Result.ok(authService.authConfig());
    }

    @GetMapping("/me")
    public Result<SysUser> me(@AuthenticationPrincipal UserDetails userDetails) {
        return Result.ok(authService.currentUser(userDetails.getUsername()));
    }

    @PutMapping("/profile")
    public Result<SysUser> updateProfile(@AuthenticationPrincipal UserDetails userDetails,
                                         @RequestBody ProfileUpdateRequest request) {
        return Result.ok(authService.updateProfile(userDetails.getUsername(), request));
    }

    @PutMapping("/password")
    public Result<Void> changePassword(@AuthenticationPrincipal UserDetails userDetails,
                                       @Valid @RequestBody ChangePasswordRequest request) {
        authService.changePassword(userDetails.getUsername(), request);
        return Result.ok();
    }
}
