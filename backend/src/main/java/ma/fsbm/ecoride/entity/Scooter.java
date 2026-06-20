package ma.fsbm.ecoride.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDateTime;
import java.util.List;

@Entity
@Table(name = "scooters")
@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class Scooter {

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(unique = true, nullable = false, length = 20)
    private String assetId;

    @Column(nullable = false, length = 100)
    private String model;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private ScooterStatus status = ScooterStatus.AVAILABLE;

    @Column(nullable = false) @Builder.Default
    private Integer batteryLevel = 100;

    @Column(nullable = false) @Builder.Default
    private Double rangeKm = 40.0;

    @Column(nullable = false) @Builder.Default
    private Integer maxSpeedKmh = 25;

    private Double latitude;
    private Double longitude;

    @Column(length = 200)
    private String lastLocation;

    @Column(nullable = false) @Builder.Default
    private Double pricePerMinute = 0.15;

    @Column(nullable = false) @Builder.Default
    private Double unlockFee = 1.00;

    @Column(nullable = false) @Builder.Default
    private Double totalKm = 0.0;

    private LocalDateTime lastMaintenanceDate;

    @OneToMany(mappedBy = "scooter", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    @ToString.Exclude
    private List<Rental> rentals;

    @UpdateTimestamp
    private LocalDateTime updatedAt;

    public enum ScooterStatus { AVAILABLE, IN_USE, LOW_BATTERY, MAINTENANCE, OFFLINE }
}
