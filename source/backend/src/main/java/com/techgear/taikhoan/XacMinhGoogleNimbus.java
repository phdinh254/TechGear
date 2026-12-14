package com.techgear.taikhoan;

import com.techgear.chung.loi.ApiException;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.security.oauth2.jwt.JwtTimestampValidator;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.stereotype.Component;

import java.util.Set;

/**
 * Kiểm tra ID token Google theo hướng dẫn của Google: chữ ký RS256 bằng khóa công khai của Google (tải và cache từ JWKS),
 * còn hạn, {@code iss} là accounts.google.com, {@code aud} đúng Client ID của TechGear.
 */
@Component
class XacMinhGoogleNimbus implements XacMinhGoogle {

    static final String JWKS_GOOGLE = "https://www.googleapis.com/oauth2/v3/certs";
    static final Set<String> NHA_PHAT_HANH_GOOGLE = Set.of("https://accounts.google.com", "accounts.google.com");

    private final GoogleProperties properties;
    private volatile JwtDecoder decoder;

    XacMinhGoogleNimbus(GoogleProperties properties) {
        this.properties = properties;
    }

    @Override
    public ThongTinGoogle xacMinh(String credential) {
        if (!properties.daCauHinh()) {
            throw ApiException.yeuCauKhongHopLe("Đăng nhập bằng Google chưa được cấu hình");
        }
        Jwt jwt;
        try {
            jwt = decoder().decode(credential);
        } catch (JwtException e) {
            throw ApiException.chuaXacThuc(TOKEN_KHONG_HOP_LE);
        }
        String email = jwt.getClaimAsString("email");
        if (email == null || email.isBlank()) {
            throw ApiException.chuaXacThuc(TOKEN_KHONG_HOP_LE);
        }
        return new ThongTinGoogle(email, Boolean.TRUE.equals(jwt.getClaimAsBoolean("email_verified")), jwt.getClaimAsString("name"));
    }

    /** Tạo lần đầu dùng (không gọi mạng lúc khởi động); NimbusJwtDecoder tự cache khóa JWKS. */
    private JwtDecoder decoder() {
        JwtDecoder d = decoder;
        if (d == null) {
            NimbusJwtDecoder moi = NimbusJwtDecoder.withJwkSetUri(JWKS_GOOGLE).build();
            moi.setJwtValidator(new DelegatingOAuth2TokenValidator<>(
                    new JwtTimestampValidator(),
                    kiemTra(jwt -> NHA_PHAT_HANH_GOOGLE.contains(jwt.getClaimAsString("iss")), "Sai nhà phát hành"),
                    kiemTra(jwt -> jwt.getAudience() != null && jwt.getAudience().contains(properties.clientId()), "Sai Client ID")));
            decoder = d = moi;
        }
        return d;
    }

    private static OAuth2TokenValidator<Jwt> kiemTra(java.util.function.Predicate<Jwt> dieuKien, String moTa) {
        OAuth2Error loi = new OAuth2Error("invalid_token", moTa, null);
        return jwt -> dieuKien.test(jwt) ? OAuth2TokenValidatorResult.success() : OAuth2TokenValidatorResult.failure(loi);
    }
}
