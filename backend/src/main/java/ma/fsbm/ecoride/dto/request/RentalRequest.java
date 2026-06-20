package ma.fsbm.ecoride.dto.request;

import jakarta.validation.constraints.*;
import lombok.Data;

@Data
public class RentalRequest {
    @NotNull
    private Long scooterId;

    @NotNull @Min(5) @Max(120)
    private Integer durationMinutes;

    @NotBlank
    private String paymentMethod;

    private Double startLatitude;
    private Double startLongitude;
}
