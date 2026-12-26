package com.campusevent.finance.api;

import com.campusevent.finance.domain.StudentService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/students")
public class StudentController {
    private final StudentService service;

    public StudentController(StudentService service) {
        this.service = service;
    }

    @GetMapping
    public List<ApiModels.StudentResponse> list(
            @RequestParam(required = false) Long classId,
            @RequestParam(required = false) String year,
            @RequestParam(required = false) String search) {
        return service.list(classId, year, search);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ApiModels.StudentResponse create(
            @Valid @RequestBody ApiModels.StudentRequest request) {
        return service.create(request);
    }

    @PutMapping("/{id}")
    public ApiModels.StudentResponse update(
            @PathVariable long id,
            @Valid @RequestBody ApiModels.StudentRequest request) {
        return service.update(id, request);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void archive(@PathVariable long id) {
        service.archive(id);
    }
}
