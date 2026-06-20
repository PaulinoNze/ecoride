package ma.fsbm.ecoride.controller;

import lombok.RequiredArgsConstructor;
import ma.fsbm.ecoride.dto.response.*;
import ma.fsbm.ecoride.entity.*;
import ma.fsbm.ecoride.repository.*;
import org.springframework.data.domain.*;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/admin")
@PreAuthorize("hasRole('ADMIN')")
@RequiredArgsConstructor
public class AdminController {

    private final UserRepository userRepository;
    private final ScooterRepository scooterRepository;
    private final RentalRepository rentalRepository;
    private final AlertRepository alertRepository;

    @GetMapping("/dashboard")
    public ResponseEntity<ApiResponse<DashboardResponse>> getDashboard() {
        LocalDateTime todayStart = LocalDate.now().atStartOfDay();

        DashboardResponse dash = DashboardResponse.builder()
                .totalUsers(userRepository.count())
                .activeRiders(userRepository.countByStatus(User.UserStatus.ACTIVE))
                .totalScooters(scooterRepository.count())
                .activeScooters(scooterRepository.countByStatus(Scooter.ScooterStatus.AVAILABLE))
                .maintenanceRequired(scooterRepository.countByStatus(Scooter.ScooterStatus.MAINTENANCE))
                .activeAlerts(alertRepository.countByResolved(false))
                .rentalsToday(rentalRepository.countByStartedAtAfter(todayStart))
                .revenueToday(rentalRepository.sumRevenueAfter(todayStart))
                .totalCo2Saved(userRepository.findAll().stream()
                        .mapToDouble(u -> u.getCo2Saved() != null ? u.getCo2Saved() : 0).sum())
                .avgBattery(scooterRepository.findAll().stream()
                        .mapToInt(Scooter::getBatteryLevel).average().orElse(0))
                .ecoWarriorGrowth(14.0)
                .build();

        return ResponseEntity.ok(ApiResponse.ok(dash));
    }

    @GetMapping("/fleet")
    public ResponseEntity<ApiResponse<List<ScooterResponse>>> getFleet(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        Page<Scooter> scooters = scooterRepository.findAll(PageRequest.of(page, size));
        List<ScooterResponse> list = scooters.getContent().stream()
                .map(ScooterResponse::from).collect(Collectors.toList());
        return ResponseEntity.ok(ApiResponse.ok(list));
    }

    @GetMapping("/users")
    public ResponseEntity<ApiResponse<?>> getUsers(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) String search) {

        Page<User> users = userRepository.searchUsers(
                search, PageRequest.of(page, size, Sort.by("createdAt").descending()));
        List<UserResponse> list = users.getContent().stream()
                .map(UserResponse::from).collect(Collectors.toList());

        return ResponseEntity.ok(ApiResponse.ok(Map.of(
                "content", list,
                "totalElements", users.getTotalElements(),
                "totalPages", users.getTotalPages()
        )));
    }

    @PatchMapping("/users/{id}/status")
    public ResponseEntity<ApiResponse<UserResponse>> updateUserStatus(
            @PathVariable Long id,
            @RequestParam User.UserStatus status) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("User not found"));
        user.setStatus(status);
        return ResponseEntity.ok(ApiResponse.ok(UserResponse.from(userRepository.save(user))));
    }

    @GetMapping("/alerts")
    public ResponseEntity<ApiResponse<List<?>>> getAlerts() {
        var alerts = alertRepository.findByResolvedFalseOrderByCreatedAtDesc();
        return ResponseEntity.ok(ApiResponse.ok(alerts));
    }

    @PatchMapping("/scooters/{id}/status")
    public ResponseEntity<ApiResponse<ScooterResponse>> updateScooterStatus(
            @PathVariable Long id,
            @RequestParam Scooter.ScooterStatus status) {
        Scooter s = scooterRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Scooter not found"));
        s.setStatus(status);
        return ResponseEntity.ok(ApiResponse.ok(ScooterResponse.from(scooterRepository.save(s))));
    }

    @PostMapping("/scooters")
    public ResponseEntity<ApiResponse<ScooterResponse>> addScooter(@RequestBody Scooter scooter) {
        if (scooter.getAssetId() == null || scooter.getAssetId().trim().isEmpty()) {
            throw new RuntimeException("Asset ID is required");
        }
        if (scooterRepository.findByAssetId(scooter.getAssetId()).isPresent()) {
            throw new RuntimeException("Scooter with Asset ID " + scooter.getAssetId() + " already exists");
        }
        if (scooter.getStatus() == null) {
            scooter.setStatus(Scooter.ScooterStatus.AVAILABLE);
        }
        if (scooter.getBatteryLevel() == null) {
            scooter.setBatteryLevel(100);
        }
        if (scooter.getRangeKm() == null) {
            scooter.setRangeKm(40.0);
        }
        if (scooter.getMaxSpeedKmh() == null) {
            scooter.setMaxSpeedKmh(25);
        }
        if (scooter.getPricePerMinute() == null) {
            scooter.setPricePerMinute(0.15);
        }
        if (scooter.getUnlockFee() == null) {
            scooter.setUnlockFee(1.00);
        }
        if (scooter.getTotalKm() == null) {
            scooter.setTotalKm(0.0);
        }
        Scooter saved = scooterRepository.save(scooter);
        return ResponseEntity.ok(ApiResponse.ok(ScooterResponse.from(saved)));
    }
}
