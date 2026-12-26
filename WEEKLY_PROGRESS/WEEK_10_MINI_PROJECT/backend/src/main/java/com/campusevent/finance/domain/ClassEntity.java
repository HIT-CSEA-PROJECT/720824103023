package com.campusevent.finance.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

@Entity
@Table(
        name = "classes",
        uniqueConstraints = @UniqueConstraint(
                name = "uq_classes_year_name",
                columnNames = {"academic_year_id", "name"}))
public class ClassEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "academic_year_id", nullable = false)
    private AcademicYearEntity academicYear;

    @Column(nullable = false, length = 32)
    private String name;

    protected ClassEntity() {
    }

    public ClassEntity(AcademicYearEntity academicYear, String name) {
        this.academicYear = academicYear;
        this.name = name;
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

    public void update(AcademicYearEntity academicYear, String name) {
        this.academicYear = academicYear;
        this.name = name;
    }
}
