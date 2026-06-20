package ma.fsbm.ecoride.dto.response;

import lombok.*;
import ma.fsbm.ecoride.entity.Scooter;
import java.time.LocalDateTime;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class ScooterResponse {
    private Long id;
    private String assetId;
    private String model;
    private Scooter.ScooterStatus status;
    private Integer batteryLevel;
    private Double rangeKm;
    private Integer maxSpeedKmh;
    private Double latitude;
    private Double longitude;
    private String lastLocation;
    private Double pricePerMinute;
    private Double unlockFee;
    private LocalDateTime updatedAt;
    private Double distanceMeters; // populated for nearby queries

    public static ScooterResponse from(Scooter s) {
        return ScooterResponse.builder()
                .id(s.getId())
                .assetId(s.getAssetId())
                .model(s.getModel())
                .status(s.getStatus())
                .batteryLevel(s.getBatteryLevel())
                .rangeKm(s.getRangeKm())
                .maxSpeedKmh(s.getMaxSpeedKmh())
                .latitude(s.getLatitude())
                .longitude(s.getLongitude())
                .lastLocation(s.getLastLocation())
                .pricePerMinute(s.getPricePerMinute())
                .unlockFee(s.getUnlockFee())
                .updatedAt(s.getUpdatedAt())
                .build();
    }
}
