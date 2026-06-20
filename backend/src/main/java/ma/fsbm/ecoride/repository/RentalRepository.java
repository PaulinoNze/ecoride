package ma.fsbm.ecoride.repository;

import ma.fsbm.ecoride.entity.Rental;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface RentalRepository extends JpaRepository<Rental, Long> {
    Page<Rental> findByUserIdOrderByStartedAtDesc(Long userId, Pageable pageable);
    Optional<Rental> findByUserIdAndStatus(Long userId, Rental.RentalStatus status);
    long countByStatus(Rental.RentalStatus status);
    long countByStartedAtAfter(LocalDateTime date);

    @Query("SELECT COALESCE(SUM(r.totalCost), 0) FROM Rental r WHERE r.startedAt >= :since AND r.status = 'COMPLETED'")
    Double sumRevenueAfter(@Param("since") LocalDateTime since);

    @Query("SELECT COALESCE(SUM(r.distanceKm), 0) FROM Rental r WHERE r.user.id = :userId AND r.status = 'COMPLETED'")
    Double sumDistanceByUser(@Param("userId") Long userId);
}
