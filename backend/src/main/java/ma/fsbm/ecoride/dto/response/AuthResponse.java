package ma.fsbm.ecoride.dto.response;

import lombok.*;
import ma.fsbm.ecoride.entity.User;
import java.time.LocalDateTime;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class AuthResponse {
    private String token;
    private UserResponse user;
}

