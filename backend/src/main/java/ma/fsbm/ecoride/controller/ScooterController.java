package ma.fsbm.ecoride.controller;

import lombok.RequiredArgsConstructor;
import ma.fsbm.ecoride.dto.response.*;
import ma.fsbm.ecoride.entity.Scooter;
import ma.fsbm.ecoride.repository.ScooterRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/scooters")
@RequiredArgsConstructor
public class ScooterController {

    private final ScooterRepository scooterRepository;

    @GetMapping
    public ResponseEntity<ApiResponse<List<ScooterResponse>>> getAllAvailable() {
        List<ScooterResponse> list = scooterRepository
                .findByStatus(Scooter.ScooterStatus.AVAILABLE)
                .stream().map(ScooterResponse::from).collect(Collectors.toList());
        return ResponseEntity.ok(ApiResponse.ok(list));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<ScooterResponse>> getById(@PathVariable Long id) {
        return scooterRepository.findById(id)
                .map(s -> ResponseEntity.ok(ApiResponse.ok(ScooterResponse.from(s))))
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/nearby")
    public ResponseEntity<ApiResponse<List<ScooterResponse>>> getNearby(
            @RequestParam double lat,
            @RequestParam double lng,
            @RequestParam(defaultValue = "2.0") double radius,
            @RequestParam(defaultValue = "20") int limit) {

        List<ScooterResponse> list = scooterRepository
                .findNearbyAvailable(lat, lng, radius, limit)
                .stream().map(s -> {
                    ScooterResponse r = ScooterResponse.from(s);
                    // Haversine distance in meters
                    double d = haversine(lat, lng, s.getLatitude(), s.getLongitude());
                    r.setDistanceMeters(d);
                    return r;
                }).collect(Collectors.toList());
        return ResponseEntity.ok(ApiResponse.ok(list));
    }

    private double haversine(double lat1, double lng1, double lat2, double lng2) {
        final double R = 6371000;
        double dLat = Math.toRadians(lat2 - lat1);
        double dLng = Math.toRadians(lng2 - lng1);
        double a = Math.sin(dLat/2)*Math.sin(dLat/2) +
                   Math.cos(Math.toRadians(lat1))*Math.cos(Math.toRadians(lat2)) *
                   Math.sin(dLng/2)*Math.sin(dLng/2);
        return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
    }
}
