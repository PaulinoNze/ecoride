package ma.fsbm.ecoride.dto.response;

import lombok.*;
import ma.fsbm.ecoride.entity.User;
import java.time.LocalDateTime;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class UserResponse {
    private Long id;
    private String fullName;
    private String email;
    private String phone;
    private String avatarUrl;
    private User.Role role;
    private User.UserStatus status;
    private Double co2Saved;
    private Double greenKm;
    private Integer ecoLevel;
    private Double ecoRating;
    private LocalDateTime createdAt;

    public static UserResponse from(User user) {
        return UserResponse.builder()
                .id(user.getId())
                .fullName(user.getFullName())
                .email(user.getEmail())
                .phone(user.getPhone())
                .avatarUrl(user.getAvatarUrl())
                .role(user.getRole())
                .status(user.getStatus())
                .co2Saved(user.getCo2Saved())
                .greenKm(user.getGreenKm())
                .ecoLevel(user.getEcoLevel())
                .ecoRating(user.getEcoRating())
                .createdAt(user.getCreatedAt())
                .build();
    }
}
