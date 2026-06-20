package ma.fsbm.ecoride.dto.response;

import lombok.*;
import ma.fsbm.ecoride.entity.Rental;
import java.time.LocalDateTime;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class RentalResponse {
    private Long id;
    private Long scooterId;
    private String scooterModel;
    private String scooterAssetId;
    private Rental.RentalStatus status;
    private Integer durationMinutes;
    private Integer actualDurationMinutes;
    private Double distanceKm;
    private Double baseFare;
    private Double durationCost;
    private Double ecoIncentive;
    private Double totalCost;
    private String routeName;
    private String paymentMethod;
    private Boolean paid;
    private LocalDateTime startedAt;
    private LocalDateTime endedAt;

    public static RentalResponse from(Rental r) {
        return RentalResponse.builder()
                .id(r.getId())
                .scooterId(r.getScooter().getId())
                .scooterModel(r.getScooter().getModel())
                .scooterAssetId(r.getScooter().getAssetId())
                .status(r.getStatus())
                .durationMinutes(r.getDurationMinutes())
                .actualDurationMinutes(r.getActualDurationMinutes())
                .distanceKm(r.getDistanceKm())
                .baseFare(r.getBaseFare())
                .durationCost(r.getDurationCost())
                .ecoIncentive(r.getEcoIncentive())
                .totalCost(r.getTotalCost())
                .routeName(r.getRouteName())
                .paymentMethod(r.getPaymentMethod())
                .paid(r.getPaid())
                .startedAt(r.getStartedAt())
                .endedAt(r.getEndedAt())
                .build();
    }
}
