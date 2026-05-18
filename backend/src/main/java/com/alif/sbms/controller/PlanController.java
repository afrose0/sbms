package com.alif.sbms.controller;

import com.alif.sbms.model.Plan;
import com.alif.sbms.repository.PlanRepository;
import com.alif.sbms.service.AuditService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/plans")
public class PlanController {
    private final PlanRepository planRepository;
    private final AuditService auditService;

    public PlanController(PlanRepository planRepository, AuditService auditService) {
        this.planRepository = planRepository;
        this.auditService = auditService;
    }

    @GetMapping
    public List<Plan> all(@RequestParam(defaultValue = "false") boolean activeOnly) {
        return activeOnly ? planRepository.findByActiveTrue() : planRepository.findAll();
    }

    @PostMapping
    public Plan create(@RequestBody Plan plan) {
        auditService.record("ADMIN", "CREATE_PLAN", "Created plan " + plan.getName());
        return planRepository.save(plan);
    }

    @PutMapping("/{id}")
    public Plan update(@PathVariable Long id, @RequestBody Plan input) {
        Plan plan = planRepository.findById(id).orElseThrow();
        plan.setName(input.getName());
        plan.setDescription(input.getDescription());
        plan.setPrice(input.getPrice());
        plan.setBillingCycle(input.getBillingCycle());
        plan.setTaxRate(input.getTaxRate());
        plan.setActive(input.isActive());
        auditService.record("ADMIN", "UPDATE_PLAN", "Updated plan " + plan.getName());
        return planRepository.save(plan);
    }

    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        Plan plan = planRepository.findById(id).orElseThrow();
        plan.setActive(false);
        planRepository.save(plan);
        auditService.record("ADMIN", "DEACTIVATE_PLAN", "Deactivated plan " + plan.getName());
    }
}
