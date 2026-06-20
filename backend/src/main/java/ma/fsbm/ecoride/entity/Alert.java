package ma.fsbm.ecoride.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import java.time.LocalDateTime;

@Entity
@Table(name = "alerts")
@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class Alert {

    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "scooter_id")
    @ToString.Exclude
    private Scooter scooter;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private AlertType type;

    @Column(nullable = false)
    private String message;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private AlertSeverity severity = AlertSeverity.MEDIUM;

    @Column(nullable = false) @Builder.Default
    private Boolean resolved = false;

    @CreationTimestamp
    private LocalDateTime createdAt;

    public enum AlertType {
        LOW_BATTERY, UNAUTHORIZED_MOVEMENT, MAINTENANCE_DUE, ACCIDENT, THEFT
    }
    public enum AlertSeverity { LOW, MEDIUM, HIGH, CRITICAL }
}
