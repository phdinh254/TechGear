package com.techgear.taikhoan;

import com.techgear.chung.loi.ApiException;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;

/**
 * Thay bộ xác minh Google thật trong kiểm thử: credential giả có dạng
 * {@code gia|email|hoTen|true/false} (cờ cuối là email_verified); chuỗi khác bị coi là token không hợp lệ.
 */
@TestConfiguration
class XacMinhGoogleGia {

    static String credential(String email, String hoTen, boolean daXacMinh) {
        return "gia|" + email + "|" + hoTen + "|" + daXacMinh;
    }

    @Bean
    @Primary
    XacMinhGoogle xacMinhGoogleGia() {
        return credential -> {
            String[] p = credential.split("\\|", -1);
            if (p.length != 4 || !p[0].equals("gia")) {
                throw ApiException.chuaXacThuc(XacMinhGoogle.TOKEN_KHONG_HOP_LE);
            }
            return new XacMinhGoogle.ThongTinGoogle(p[1], Boolean.parseBoolean(p[3]), p[2].isEmpty() ? null : p[2]);
        };
    }
}
