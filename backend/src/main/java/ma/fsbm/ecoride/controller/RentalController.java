package ma.fsbm.ecoride.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import ma.fsbm.ecoride.dto.request.RentalRequest;
import ma.fsbm.ecoride.dto.response.*;
import ma.fsbm.ecoride.entity.*;
import ma.fsbm.ecoride.exception.BadRequestException;
import ma.fsbm.ecoride.repository.*;
import org.springframework.data.domain.*;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/rentals")
@RequiredArgsConstructor
public class RentalController {

    private final RentalRepository rentalRepository;
    private final ScooterRepository scooterRepository;
    private final UserRepository userRepository;

    @PostMapping
    public ResponseEntity<ApiResponse<RentalResponse>> createRental(
            @Valid @RequestBody RentalRequest req,
            @AuthenticationPrincipal UserDetails userDetails) {

        User user = userRepository.findByEmail(userDetails.getUsername())
                .orElseThrow(() -> new BadRequestException("User not found"));

        // Check no active rental
        if (rentalRepository.findByUserIdAndStatus(user.getId(), Rental.RentalStatus.IN_PROGRESS).isPresent()) {
            throw new BadRequestException("You already have an active rental");
        }

        Scooter scooter = scooterRepository.findById(req.getScooterId())
                .orElseThrow(() -> new BadRequestException("Scooter not found"));

        if (scooter.getStatus() != Scooter.ScooterStatus.AVAILABLE) {
            throw new BadRequestException("Scooter is not available");
        }

        double baseFare = scooter.getUnlockFee();
        double durationCost = scooter.getPricePerMinute() * req.getDurationMinutes();
        double ecoIncentive = user.getEcoLevel() >= 3 ? 1.50 : 0.0;
        double total = baseFare + durationCost - ecoIncentive;

        Rental rental = Rental.builder()
                .user(user)
                .scooter(scooter)
                .durationMinutes(req.getDurationMinutes())
                .baseFare(baseFare)
                .durationCost(durationCost)
                .ecoIncentive(ecoIncentive)
                .totalCost(Math.max(total, 0))
                .paymentMethod(req.getPaymentMethod())
                .paid(true)
                .startLatitude(req.getStartLatitude())
                .startLongitude(req.getStartLongitude())
                .status(Rental.RentalStatus.IN_PROGRESS)
                .build();

        scooter.setStatus(Scooter.ScooterStatus.IN_USE);
        scooterRepository.save(scooter);

        Rental saved = rentalRepository.save(rental);
        return ResponseEntity.ok(ApiResponse.ok("Rental started", RentalResponse.from(saved)));
    }

    @PostMapping("/{id}/end")
    public ResponseEntity<ApiResponse<RentalResponse>> endRental(
            @PathVariable Long id,
            @AuthenticationPrincipal UserDetails userDetails) {

        User user = userRepository.findByEmail(userDetails.getUsername())
                .orElseThrow(() -> new BadRequestException("User not found"));

        Rental rental = rentalRepository.findById(id)
                .orElseThrow(() -> new BadRequestException("Rental not found"));

        if (!rental.getUser().getId().equals(user.getId())) {
            throw new BadRequestException("Not your rental");
        }

        rental.setStatus(Rental.RentalStatus.COMPLETED);
        rental.setEndedAt(LocalDateTime.now());

        // Update scooter
        Scooter sc = rental.getScooter();
        sc.setStatus(Scooter.ScooterStatus.AVAILABLE);
        if (sc.getBatteryLevel() > 5) sc.setBatteryLevel(sc.getBatteryLevel() - 5);
        scooterRepository.save(sc);

        // Update user stats
        double co2 = (rental.getDurationMinutes() / 60.0) * 0.8;
        user.setCo2Saved(user.getCo2Saved() + co2);
        user.setGreenKm(user.getGreenKm() + (rental.getDurationMinutes() / 60.0 * 15));
        userRepository.save(user);

        return ResponseEntity.ok(ApiResponse.ok("Rental ended", RentalResponse.from(rentalRepository.save(rental))));
    }

    @GetMapping("/my")
    public ResponseEntity<ApiResponse<?>> getMyRentals(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @AuthenticationPrincipal UserDetails userDetails) {

        User user = userRepository.findByEmail(userDetails.getUsername())
                .orElseThrow(() -> new BadRequestException("User not found"));

        Page<Rental> rentals = rentalRepository.findByUserIdOrderByStartedAtDesc(
                user.getId(), PageRequest.of(page, size));

        var content = rentals.getContent().stream()
                .map(RentalResponse::from).collect(Collectors.toList());

        return ResponseEntity.ok(ApiResponse.ok(content));
    }
}
