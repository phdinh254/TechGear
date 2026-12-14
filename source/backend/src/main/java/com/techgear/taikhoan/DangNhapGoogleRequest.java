package com.techgear.taikhoan;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** {@code credential}: ID token Google Identity Services trả về cho frontend. */
public record DangNhapGoogleRequest(@NotBlank @Size(max = 4096) String credential) {
}
