package com.techgear.taikhoan;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.Test;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.emptyOrNullString;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Import(XacMinhGoogleGia.class)
class DangNhapGoogleIT extends KiemThuTaiKhoan {

    private org.springframework.test.web.servlet.ResultActions dangNhapGoogle(String credential) throws Exception {
        return mvc.perform(post("/api/auth/google").contentType(MediaType.APPLICATION_JSON)
                .content("{\"credential\":\"%s\"}".formatted(credential)));
    }

    @Test
    void emailMoiTaoTaiKhoanKhachHangVaTraToken() throws Exception {
        String email = emailMoi();
        String json = dangNhapGoogle(XacMinhGoogleGia.credential(email.toUpperCase(), "Lê Thị Google", true))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token", not(emptyOrNullString())))
                .andExpect(jsonPath("$.nguoiDung.email").value(email))
                .andExpect(jsonPath("$.nguoiDung.hoTen").value("Lê Thị Google"))
                .andExpect(jsonPath("$.nguoiDung.vaiTro").value("khach_hang"))
                .andReturn().getResponse().getContentAsString();

        mvc.perform(get("/api/auth/toi").header("Authorization", "Bearer " + JsonPath.read(json, "$.token")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.email").value(email));
        // tài khoản Google vẫn có mật khẩu băm ngẫu nhiên (cột NOT NULL), không ai biết – muốn đăng nhập bằng mật khẩu thì dùng "Quên mật khẩu"
        assertThat(jdbc.queryForObject("SELECT mat_khau FROM nguoi_dung WHERE email = ?", String.class, email)).startsWith("$2");
    }

    @Test
    void emailDaDangKyDangNhapVaoDungTaiKhoanCu() throws Exception {
        String email = emailMoi();
        dangKy(email);
        Long id = idCua(email);

        dangNhapGoogle(XacMinhGoogleGia.credential(email, "Tên khác từ Google", true))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.nguoiDung.id").value(id))
                .andExpect(jsonPath("$.nguoiDung.hoTen").value("Nguyễn Văn An"));
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM nguoi_dung WHERE email = ?", Integer.class, email)).isEqualTo(1);

        // mật khẩu cũ vẫn dùng được
        mvc.perform(post("/api/auth/dang-nhap").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"email\":\"%s\",\"matKhau\":\"matkhau123\"}".formatted(email)))
                .andExpect(status().isOk());
    }

    @Test
    void khongCoTenGoogleThiLayPhanTruocAcongCuaEmail() throws Exception {
        String email = emailMoi();
        dangNhapGoogle(XacMinhGoogleGia.credential(email, "", true))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.nguoiDung.hoTen").value(email.substring(0, email.indexOf('@'))));
    }

    @Test
    void emailGoogleChuaXacMinhBiTuChoi401() throws Exception {
        String email = emailMoi();
        dangNhapGoogle(XacMinhGoogleGia.credential(email, "Ai đó", false))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.thongBao").value("Email Google chưa được xác minh"));
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM nguoi_dung WHERE email = ?", Integer.class, email)).isZero();
    }

    @Test
    void tokenKhongHopLeLa401() throws Exception {
        dangNhapGoogle("khong-phai-token")
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.thongBao").value(XacMinhGoogle.TOKEN_KHONG_HOP_LE));
    }

    @Test
    void thieuCredentialLa400() throws Exception {
        mvc.perform(post("/api/auth/google").contentType(MediaType.APPLICATION_JSON).content("{}"))
                .andExpect(status().isBadRequest());
    }

    @Test
    void taiKhoanBiKhoaLa403() throws Exception {
        String email = emailMoi();
        dangKy(email);
        jdbc.update("UPDATE nguoi_dung SET trang_thai = 'bi_khoa' WHERE email = ?", email);
        em.flush();
        em.clear();
        dangNhapGoogle(XacMinhGoogleGia.credential(email, "Bị khóa", true))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.thongBao").value("Tài khoản đã bị khóa"));
    }
}
