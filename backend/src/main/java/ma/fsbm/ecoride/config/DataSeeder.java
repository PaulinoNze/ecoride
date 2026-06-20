package ma.fsbm.ecoride.config;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import ma.fsbm.ecoride.entity.*;
import ma.fsbm.ecoride.repository.*;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
@RequiredArgsConstructor
@Slf4j
public class DataSeeder implements CommandLineRunner {

    private final UserRepository userRepository;
    private final ScooterRepository scooterRepository;
    private final AlertRepository alertRepository;
    private final PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) {
        if (userRepository.count() > 0) {
            log.info("Database already seeded, skipping...");
            return;
        }

        log.info("Seeding database...");

        // ── Admin user ───────────────────────────────────────
        User admin = User.builder()
                .fullName("Admin EcoRide")
                .email("admin@ecoride.ma")
                .password(passwordEncoder.encode("Admin123!"))
                .role(User.Role.ADMIN)
                .co2Saved(42.5)
                .greenKm(350.0)
                .ecoLevel(5)
                .build();

        User user1 = User.builder()
                .fullName("Alex Green")
                .email("user@ecoride.ma")
                .password(passwordEncoder.encode("User123!"))
                .role(User.Role.USER)
                .co2Saved(12.4)
                .greenKm(87.0)
                .ecoLevel(3)
                .ecoRating(4.8)
                .build();

        User user2 = User.builder()
                .fullName("Mila Belova")
                .email("mila@ecoride.ma")
                .password(passwordEncoder.encode("User123!"))
                .role(User.Role.USER)
                .status(User.UserStatus.FLAGGED)
                .co2Saved(2.1)
                .greenKm(12.0)
                .ecoLevel(1)
                .ecoRating(2.1)
                .build();

        userRepository.saveAll(List.of(admin, user1, user2));

        // ── Scooters (Casablanca coordinates) ───────────────
        double[][] coords = {
            {33.5731, -7.5898}, {33.5795, -7.6147}, {33.5882, -7.6114},
            {33.5643, -7.6198}, {33.5950, -7.5812}, {33.5710, -7.6320},
            {33.5830, -7.6050}, {33.5675, -7.5750}, {33.5920, -7.6210},
            {33.5760, -7.5980}, {33.5690, -7.6400}, {33.5840, -7.5900}
        };
        String[] models = {
            "EcoPulse Pro V2", "Urban Sprint Pro", "EcoFlash X1", "CityRider S3",
            "GreenWave V1", "EcoPulse Pro V2", "Urban Sprint Pro", "EcoFlash X1",
            "CityRider S3", "GreenWave V1", "EcoPulse Pro V2", "Urban Sprint S2"
        };
        Scooter.ScooterStatus[] statuses = {
            Scooter.ScooterStatus.AVAILABLE, Scooter.ScooterStatus.AVAILABLE,
            Scooter.ScooterStatus.AVAILABLE, Scooter.ScooterStatus.AVAILABLE,
            Scooter.ScooterStatus.AVAILABLE, Scooter.ScooterStatus.AVAILABLE,
            Scooter.ScooterStatus.LOW_BATTERY, Scooter.ScooterStatus.MAINTENANCE,
            Scooter.ScooterStatus.AVAILABLE, Scooter.ScooterStatus.AVAILABLE,
            Scooter.ScooterStatus.IN_USE, Scooter.ScooterStatus.AVAILABLE
        };
        int[] batteries = {87, 92, 64, 78, 95, 88, 12, 45, 73, 61, 55, 99};

        for (int i = 0; i < coords.length; i++) {
            scooterRepository.save(Scooter.builder()
                    .assetId("ER-" + String.format("%04d", 1000 + i))
                    .model(models[i])
                    .latitude(coords[i][0])
                    .longitude(coords[i][1])
                    .status(statuses[i])
                    .batteryLevel(batteries[i])
                    .rangeKm(batteries[i] * 0.4)
                    .lastLocation("Casablanca, Zone " + (i + 1))
                    .build());
        }

        // ── Sample alert ─────────────────────────────────────
        Scooter sc = scooterRepository.findAll().get(6);
        alertRepository.save(Alert.builder()
                .scooter(sc)
                .type(Alert.AlertType.LOW_BATTERY)
                .message("Scooter " + sc.getAssetId() + " battery at 12% in Zone 7")
                .severity(Alert.AlertSeverity.HIGH)
                .build());

        log.info("Database seeded successfully!");
        log.info("Admin: admin@ecoride.ma / Admin123!");
        log.info("User:  user@ecoride.ma  / User123!");
    }
}
