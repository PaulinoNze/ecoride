package ma.fsbm.ecoride.service.impl;

import lombok.RequiredArgsConstructor;
import ma.fsbm.ecoride.dto.request.*;
import ma.fsbm.ecoride.dto.response.*;
import ma.fsbm.ecoride.entity.User;
import ma.fsbm.ecoride.exception.BadRequestException;
import ma.fsbm.ecoride.repository.UserRepository;
import ma.fsbm.ecoride.security.JwtUtil;
import org.springframework.security.authentication.*;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtil jwtUtil;
    private final AuthenticationManager authenticationManager;
    private final UserDetailsServiceImpl userDetailsService;

    public AuthResponse register(RegisterRequest req) {
        if (userRepository.existsByEmail(req.getEmail())) {
            throw new BadRequestException("Email already in use");
        }
        User user = User.builder()
                .fullName(req.getFullName())
                .email(req.getEmail())
                .password(passwordEncoder.encode(req.getPassword()))
                .phone(req.getPhone())
                .role(User.Role.USER)
                .build();
        userRepository.save(user);
        String token = generateToken(user.getEmail());
        return AuthResponse.builder().token(token).user(UserResponse.from(user)).build();
    }

    public AuthResponse login(LoginRequest req) {
        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(req.getEmail(), req.getPassword()));
        User user = userRepository.findByEmail(req.getEmail())
                .orElseThrow(() -> new BadRequestException("User not found"));
        String token = generateToken(user.getEmail());
        return AuthResponse.builder().token(token).user(UserResponse.from(user)).build();
    }

    private String generateToken(String email) {
        UserDetails ud = userDetailsService.loadUserByUsername(email);
        return jwtUtil.generateToken(ud);
    }
}
