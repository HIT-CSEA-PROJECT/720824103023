package com.campusevent.finance.domain;

import com.campusevent.finance.api.ApiModels;
import com.campusevent.finance.api.ApiException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Locale;
import java.util.Objects;

@Service
@Transactional
public class ClassService {
    private final ClassRepository classes;
    private final StudentRepository students;
    private final AcademicYearRepository academicYears;
    private final CampusEventRepository events;

    public ClassService(
            ClassRepository classes,
            StudentRepository students,
            AcademicYearRepository academicYears,
            CampusEventRepository events) {
        this.classes = classes;
        this.students = students;
        this.academicYears = academicYears;
        this.events = events;
    }

    @Transactional(readOnly = true)
    public List<ApiModels.ClassResponse> listClasses() {
        return classes.findAllByOrderByAcademicYearIdAscNameAsc()
                .stream()
                .map(item -> new ApiModels.ClassResponse(
                        item.getId(),
                        item.getName(),
                        item.getAcademicYear().getCode(),
                        item.getAcademicYear().getName(),
                        students.countByActiveTrueAndStudentClassId(item.getId())))
                .toList();
    }

    @Transactional(readOnly = true)
    public List<ApiModels.ClassResponse> listClasses(String year) {
        return listClasses().stream()
                .filter(item -> year == null || year.isBlank()
                        || item.academicYearCode().equalsIgnoreCase(year.trim())
                        || item.academicYear().equalsIgnoreCase(year.trim()))
                .toList();
    }

    public ApiModels.ClassResponse create(ApiModels.ClassRequest request) {
        var year = academicYears.findByCode(request.academicYearCode().trim())
                .orElseThrow(() -> ApiException.notFound("Academic year not found."));
        String name = request.name().trim().toUpperCase(Locale.ROOT);
        ensureUnique(name, year.getCode(), null);
        ClassEntity created = classes.save(new ClassEntity(year, name));
        return response(created);
    }

    public ApiModels.ClassResponse update(long id, ApiModels.ClassRequest request) {
        ClassEntity item = classes.findById(id)
                .orElseThrow(() -> ApiException.notFound("Class not found."));
        var year = academicYears.findByCode(request.academicYearCode().trim())
                .orElseThrow(() -> ApiException.notFound("Academic year not found."));
        String name = request.name().trim().toUpperCase(Locale.ROOT);
        ensureUnique(name, year.getCode(), id);
        item.update(year, name);
        return response(item);
    }

    public void delete(long id) {
        ClassEntity item = classes.findById(id)
                .orElseThrow(() -> ApiException.notFound("Class not found."));
        if (students.existsByStudentClassId(id) || events.existsByClassesId(id)) {
            throw ApiException.conflict(
                    "A class with students or event history cannot be deleted.");
        }
        classes.delete(item);
    }

    private ApiModels.ClassResponse response(ClassEntity item) {
        return new ApiModels.ClassResponse(
                item.getId(),
                item.getName(),
                item.getAcademicYear().getCode(),
                item.getAcademicYear().getName(),
                students.countByActiveTrueAndStudentClassId(item.getId()));
    }

    private void ensureUnique(String name, String academicYearCode, Long excludedId) {
        classes.findAllByOrderByAcademicYearIdAscNameAsc().stream()
                .filter(item -> item.getName().equalsIgnoreCase(name)
                        && item.getAcademicYear().getCode()
                                .equalsIgnoreCase(academicYearCode))
                .filter(item -> !Objects.equals(item.getId(), excludedId))
                .findAny()
                .ifPresent(item -> {
                    throw ApiException.conflict(
                            "A class with this name already exists for the academic year.");
                });
    }
}
