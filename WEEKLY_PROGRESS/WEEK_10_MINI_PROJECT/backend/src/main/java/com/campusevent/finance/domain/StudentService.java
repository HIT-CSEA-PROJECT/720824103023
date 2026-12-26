package com.campusevent.finance.domain;

import com.campusevent.finance.api.ApiException;
import com.campusevent.finance.api.ApiModels;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Locale;

@Service
@Transactional
public class StudentService {
    private final StudentRepository students;
    private final ClassRepository classes;
    private final CampusEventRepository events;
    private final EventParticipantRepository participants;

    public StudentService(
            StudentRepository students,
            ClassRepository classes,
            CampusEventRepository events,
            EventParticipantRepository participants) {
        this.students = students;
        this.classes = classes;
        this.events = events;
        this.participants = participants;
    }

    @Transactional(readOnly = true)
    public List<ApiModels.StudentResponse> list(
            Long classId,
            String year,
            String search) {
        String query = search == null ? "" : search.trim().toLowerCase(Locale.ROOT);
        return students.findAllByActiveTrueOrderByNameAsc()
                .stream()
                .filter(student -> classId == null
                        || student.getStudentClass().getId().equals(classId))
                .filter(student -> year == null || year.isBlank()
                        || student.getStudentClass().getAcademicYear()
                                .getCode().equalsIgnoreCase(year.trim())
                        || student.getStudentClass().getAcademicYear()
                                .getName().equalsIgnoreCase(year.trim()))
                .filter(student -> query.isBlank()
                        || student.getName().toLowerCase(Locale.ROOT).contains(query)
                        || student.getRegisterNumber()
                                .toLowerCase(Locale.ROOT).contains(query))
                .map(this::response)
                .toList();
    }

    public ApiModels.StudentResponse create(ApiModels.StudentRequest request) {
        String registerNumber = normalizeRegisterNumber(request.registerNumber());
        if (students.existsByRegisterNumberIgnoreCase(registerNumber)) {
            throw ApiException.conflict("Register number is already in use.");
        }
        ClassEntity studentClass = classById(request.classId());
        StudentEntity student = students.save(new StudentEntity(
                request.name().trim(),
                registerNumber,
                studentClass,
                normalizeOptional(request.email()),
                normalizeOptional(request.phoneNumber())));
        synchronizeCurrentEvents(student);
        return response(student);
    }

    public ApiModels.StudentResponse update(
            long id,
            ApiModels.StudentRequest request) {
        StudentEntity student = findActive(id);
        String registerNumber = normalizeRegisterNumber(request.registerNumber());
        students.findByRegisterNumberIgnoreCase(registerNumber)
                .filter(existing -> !existing.getId().equals(id))
                .ifPresent(existing -> {
                    throw ApiException.conflict("Register number is already in use.");
                });
        student.update(
                request.name().trim(),
                registerNumber,
                classById(request.classId()),
                normalizeOptional(request.email()),
                normalizeOptional(request.phoneNumber()));
        synchronizeCurrentEvents(student);
        return response(student);
    }

    public void archive(long id) {
        findActive(id).archive();
    }

    @Transactional(readOnly = true)
    public StudentEntity findActive(long id) {
        return students.findByIdAndActiveTrue(id)
                .orElseThrow(() -> ApiException.notFound("Student not found."));
    }

    @Transactional(readOnly = true)
    public ApiModels.StudentResponse response(StudentEntity student) {
        ClassEntity studentClass = student.getStudentClass();
        return new ApiModels.StudentResponse(
                student.getId(),
                student.getName(),
                student.getRegisterNumber(),
                studentClass.getId(),
                studentClass.getName(),
                studentClass.getAcademicYear().getName(),
                student.getEmail(),
                student.getPhoneNumber(),
                student.isActive());
    }

    private ClassEntity classById(long id) {
        return classes.findById(id)
                .orElseThrow(() -> ApiException.notFound("Class not found."));
    }

    private void synchronizeCurrentEvents(StudentEntity student) {
        events.findAllByOrderByEventDateDesc().stream()
                .filter(event -> event.getStatus() == EventStatus.UPCOMING
                        || event.getStatus() == EventStatus.IN_PROGRESS)
                .filter(event -> event.getAcademicYear().getId().equals(
                        student.getStudentClass().getAcademicYear().getId()))
                .filter(event -> event.getClasses().stream()
                        .anyMatch(item -> item.getId().equals(
                                student.getStudentClass().getId())))
                .filter(event -> !participants.existsByEventIdAndStudentId(
                        event.getId(), student.getId()))
                .forEach(event -> participants.save(new EventParticipantEntity(
                        event,
                        student,
                        student.getStudentClass(),
                        event.getParticipationFee())));
    }

    private String normalizeRegisterNumber(String registerNumber) {
        return registerNumber.trim().toUpperCase(Locale.ROOT);
    }

    private String normalizeOptional(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
