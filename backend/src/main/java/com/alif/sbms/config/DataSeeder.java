package com.alif.sbms.config;

import com.alif.sbms.model.*;
import com.alif.sbms.repository.PlanRepository;
import com.alif.sbms.repository.UserRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;

@Component
public class DataSeeder implements CommandLineRunner {
    private final UserRepository userRepository;
    private final PlanRepository planRepository;

    public DataSeeder(UserRepository userRepository, PlanRepository planRepository) {
        this.userRepository = userRepository;
        this.planRepository = planRepository;
    }

    @Override
    public void run(String... args) {
        seedUser("Admin", "admin@sbms.local", "admin123", Role.ADMIN);
        seedUser("Customer", "customer@sbms.local", "customer123", Role.CUSTOMER);
        seedUser("Finance Officer", "finance@sbms.local", "finance123", Role.FINANCE_OFFICER);

        if (planRepository.count() == 0) {
            seedPlan("Starter", "For small teams and lab demos", "499.00", BillingCycle.MONTHLY, "5.00");
            seedPlan("Business", "Recurring billing for growing companies", "1499.00", BillingCycle.MONTHLY, "7.50");
            seedPlan("Enterprise", "Annual billing with finance reporting", "12999.00", BillingCycle.YEARLY, "10.00");
        }
    }

    private void seedUser(String name, String email, String password, Role role) {
        userRepository.findByEmail(email).orElseGet(() -> {
            AppUser user = new AppUser();
            user.setName(name);
            user.setEmail(email);
            user.setPasswordHash(password);
            user.setRole(role);
            return userRepository.save(user);
        });
    }

    private void seedPlan(String name, String description, String price, BillingCycle cycle, String taxRate) {
        Plan plan = new Plan();
        plan.setName(name);
        plan.setDescription(description);
        plan.setPrice(new BigDecimal(price));
        plan.setBillingCycle(cycle);
        plan.setTaxRate(new BigDecimal(taxRate));
        planRepository.save(plan);
    }
}
