package com.campusevent.finance.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;

import java.time.Instant;
@Entity
@Table(name = "students")
public class StudentEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "class_id", nullable = false)
    private ClassEntity studentClass;

    @Column(nullable = false, length = 160)
    private String name;

    @Column(name = "register_number", nullable = false, unique = true, length = 64)
    private String registerNumber;

    @Column(length = 254)
    private String email;

    @Column(name = "phone_number", length = 32)
    private String phoneNumber;

    @Column(nullable = false)
    private boolean active = true;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    protected StudentEntity() {
    }

    public StudentEntity(
            String name,
            String registerNumber,
            ClassEntity studentClass,
            String email,
            String phoneNumber) {
        this.name = name;
        this.registerNumber = registerNumber;
        this.studentClass = studentClass;
        this.email = email;
        this.phoneNumber = phoneNumber;
    }

    @PreUpdate
    void updateTimestamp() {
        updatedAt = Instant.now();
    }

    public Long getId() {
        return id;
    }

    public ClassEntity getStudentClass() {
        return studentClass;
    }

    public String getName() {
        return name;
    }

    public String getRegisterNumber() {
        return registerNumber;
    }

    public boolean isActive() {
        return active;
    }

    public String getEmail() {
        return email;
    }

    public String getPhoneNumber() {
        return phoneNumber;
    }

    public void update(
            String name,
            String registerNumber,
            ClassEntity studentClass,
            String email,
            String phoneNumber) {
        this.name = name;
        this.registerNumber = registerNumber;
        this.studentClass = studentClass;
        this.email = email;
        this.phoneNumber = phoneNumber;
    }

    public void archive() {
        active = false;
    }
}
