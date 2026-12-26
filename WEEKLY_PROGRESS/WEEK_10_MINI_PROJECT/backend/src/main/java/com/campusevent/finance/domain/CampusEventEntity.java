package com.campusevent.finance.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.JoinTable;
import jakarta.persistence.ManyToMany;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "events")
public class CampusEventEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "academic_year_id", nullable = false)
    private AcademicYearEntity academicYear;

    @Column(nullable = false, length = 160)
    private String name;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String description;

    @Column(name = "event_date", nullable = false)
    private LocalDate eventDate;

    @Column(name = "participation_fee", nullable = false, precision = 12, scale = 2)
    private BigDecimal participationFee;

    @Column(nullable = false, precision = 12, scale = 2)
    private BigDecimal budget;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 32)
    private EventStatus status;

    @ManyToMany(fetch = FetchType.LAZY)
    @JoinTable(
            name = "event_classes",
            joinColumns = @JoinColumn(name = "event_id"),
            inverseJoinColumns = @JoinColumn(name = "class_id"))
    private Set<ClassEntity> classes = new HashSet<>();

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    protected CampusEventEntity() {
    }

    public CampusEventEntity(
            AcademicYearEntity academicYear,
            String name,
            String description,
            LocalDate eventDate,
            BigDecimal participationFee,
            BigDecimal budget,
            EventStatus status,
            Set<ClassEntity> classes) {
        this.academicYear = academicYear;
        this.name = name;
        this.description = description;
        this.eventDate = eventDate;
        this.participationFee = participationFee;
        this.budget = budget;
        this.status = status;
        this.classes = new HashSet<>(classes);
    }

    @PreUpdate
    void updateTimestamp() {
        updatedAt = Instant.now();
    }

    public void update(
            AcademicYearEntity academicYear,
            String name,
            String description,
            LocalDate eventDate,
            BigDecimal participationFee,
            BigDecimal budget,
            EventStatus status,
            Set<ClassEntity> classes) {
        this.academicYear = academicYear;
        this.name = name;
        this.description = description;
        this.eventDate = eventDate;
        this.participationFee = participationFee;
        this.budget = budget;
        this.status = status;
        this.classes = new HashSet<>(classes);
    }

    public Long getId() {
        return id;
    }

    public AcademicYearEntity getAcademicYear() {
        return academicYear;
    }

    public String getName() {
        return name;
    }

    public String getDescription() {
        return description;
    }

    public LocalDate getEventDate() {
        return eventDate;
    }

    public BigDecimal getParticipationFee() {
        return participationFee;
    }

    public BigDecimal getBudget() {
        return budget;
    }

    public EventStatus getStatus() {
        return status;
    }

    public Set<ClassEntity> getClasses() {
        return Set.copyOf(classes);
    }
}
