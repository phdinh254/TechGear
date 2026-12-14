package com.techgear.taikhoan;

import org.springframework.boot.context.properties.ConfigurationProperties;

/** Client ID của OAuth client "Web application" tạo trên Google Cloud Console; để trống thì tắt đăng nhập Google. */
@ConfigurationProperties("app.google")
public record GoogleProperties(String clientId) {

    public boolean daCauHinh() {
        return clientId != null && !clientId.isBlank();
    }
}
