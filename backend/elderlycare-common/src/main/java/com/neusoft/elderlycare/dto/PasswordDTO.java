package com.neusoft.elderlycare.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
@Schema(description = "修改密码请求参数")
public class PasswordDTO {
    @NotBlank(message = "新密码不能为空")
    @Size(min = 8, max = 50, message = "密码至少8位")
    @Schema(description = "新密码", example = "Abcdefg1")
    private String password;
}
