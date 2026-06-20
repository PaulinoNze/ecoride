package ma.fsbm.ecoride.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import java.time.LocalDateTime;

@Entity
@Table(name = "rentals")
@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class Rental {

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    @ToString.Exclude
    private User user;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "scooter_id", nullable = false)
    @ToString.Exclude
    private Scooter scooter;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private RentalStatus status = RentalStatus.IN_PROGRESS;

    @Column(nullable = false)
    private Integer durationMinutes;

    private Integer actualDurationMinutes;
    private Double distanceKm;

    @Column(nullable = false)
    private Double baseFare;

    @Column(nullable = false)
    private Double durationCost;

    @Builder.Default
    private Double ecoIncentive = 0.0;

    @Column(nullable = false)
    private Double totalCost;

    @Column(length = 100)
    private String routeName;

    private Double startLatitude;
    private Double startLongitude;

    @Column(length = 50)
    private String paymentMethod;

    @Column(nullable = false) @Builder.Default
    private Boolean paid = false;

    @CreationTimestamp
    private LocalDateTime startedAt;

    private LocalDateTime endedAt;

    public enum RentalStatus { IN_PROGRESS, COMPLETED, CANCELLED }
}
