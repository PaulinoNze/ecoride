package ma.fsbm.ecoride.controller;

import lombok.RequiredArgsConstructor;
import ma.fsbm.ecoride.dto.response.*;
import ma.fsbm.ecoride.exception.BadRequestException;
import ma.fsbm.ecoride.repository.UserRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/users")
@RequiredArgsConstructor
public class UserController {

    private final UserRepository userRepository;

    @GetMapping("/profile")
    public ResponseEntity<ApiResponse<UserResponse>> getProfile(
            @AuthenticationPrincipal UserDetails userDetails) {
        return userRepository.findByEmail(userDetails.getUsername())
                .map(u -> ResponseEntity.ok(ApiResponse.ok(UserResponse.from(u))))
                .orElseThrow(() -> new BadRequestException("User not found"));
    }
}
