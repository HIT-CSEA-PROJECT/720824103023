package com.campusevent.finance.api;

import com.campusevent.finance.domain.ClassService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/classes")
public class ClassController {
    private final ClassService service;

    public ClassController(ClassService service) {
        this.service = service;
    }

    @GetMapping
    public List<ApiModels.ClassResponse> listClasses(
            @RequestParam(required = false) String year) {
        return service.listClasses(year);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ApiModels.ClassResponse create(
            @Valid @RequestBody ApiModels.ClassRequest request) {
        return service.create(request);
    }

    @PutMapping("/{id}")
    public ApiModels.ClassResponse update(
            @PathVariable long id,
            @Valid @RequestBody ApiModels.ClassRequest request) {
        return service.update(id, request);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable long id) {
        service.delete(id);
    }
}
