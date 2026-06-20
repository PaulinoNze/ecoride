package ma.fsbm.ecoride.dto.response;

import lombok.*;

@Data @Builder @NoArgsConstructor @AllArgsConstructor
public class DashboardResponse {
    private long totalUsers;
    private long activeRiders;
    private long totalScooters;
    private long activeScooters;
    private long maintenanceRequired;
    private long activeAlerts;
    private long rentalsToday;
    private double revenueToday;
    private double totalCo2Saved;
    private double avgBattery;
    private double ecoWarriorGrowth;
}
