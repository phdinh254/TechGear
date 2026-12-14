package com.techgear.taikhoan;

import com.techgear.chung.loi.ApiException;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;

import static org.assertj.core.api.Assertions.assertThatThrownBy;

class XacMinhGoogleNimbusTest {

    @Test
    void chuaCauHinhClientIdLa400() {
        for (String clientId : new String[]{null, "", "  "}) {
            assertThatThrownBy(() -> new XacMinhGoogleNimbus(new GoogleProperties(clientId)).xacMinh("bat-ky"))
                    .isInstanceOfSatisfying(ApiException.class, e -> org.assertj.core.api.Assertions.assertThat(e.getTrangThai()).isEqualTo(HttpStatus.BAD_REQUEST))
                    .hasMessage("Đăng nhập bằng Google chưa được cấu hình");
        }
    }

    @Test
    void tokenKhongPhaiJwtLa401() {
        assertThatThrownBy(() -> new XacMinhGoogleNimbus(new GoogleProperties("abc.apps.googleusercontent.com")).xacMinh("khong-phai-jwt"))
                .isInstanceOfSatisfying(ApiException.class, e -> org.assertj.core.api.Assertions.assertThat(e.getTrangThai()).isEqualTo(HttpStatus.UNAUTHORIZED))
                .hasMessage(XacMinhGoogle.TOKEN_KHONG_HOP_LE);
    }
}
