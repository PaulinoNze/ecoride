package ma.fsbm.ecoride.repository;

import ma.fsbm.ecoride.entity.Scooter;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;

@Repository
public interface ScooterRepository extends JpaRepository<Scooter, Long> {

    Optional<Scooter> findByAssetId(String assetId);
    List<Scooter> findByStatus(Scooter.ScooterStatus status);
    long countByStatus(Scooter.ScooterStatus status);

    @Query(value = """
        SELECT *, (
            6371 * ACOS(
                COS(RADIANS(:lat)) * COS(RADIANS(latitude)) *
                COS(RADIANS(longitude) - RADIANS(:lng)) +
                SIN(RADIANS(:lat)) * SIN(RADIANS(latitude))
            )
        ) AS distance
        FROM scooters
        WHERE status = 'AVAILABLE'
        AND latitude IS NOT NULL
        HAVING distance <= :radiusKm
        ORDER BY distance ASC
        LIMIT :limit
        """, nativeQuery = true)
    List<Scooter> findNearbyAvailable(
            @Param("lat") double lat,
            @Param("lng") double lng,
            @Param("radiusKm") double radiusKm,
            @Param("limit") int limit
    );
}
