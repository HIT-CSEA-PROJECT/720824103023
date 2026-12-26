package com.campusevent.finance.api;

import com.campusevent.finance.domain.EventService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.time.LocalDate;

@RestController
@RequestMapping("/api/events")
public class EventController {
    private final EventService service;

    public EventController(EventService service) {
        this.service = service;
    }

    @GetMapping
    public List<ApiModels.EventResponse> list(
            @RequestParam(required = false) String year,
            @RequestParam(required = false) com.campusevent.finance.domain.EventStatus status,
            @RequestParam(required = false) LocalDate from,
            @RequestParam(required = false) LocalDate to) {
        return service.list(year, status, from, to);
    }

    @GetMapping("/{id}")
    public ApiModels.EventResponse detail(@PathVariable long id) {
        return service.detail(id);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable long id) {
        service.delete(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ApiModels.EventResponse create(
            @Valid @RequestBody ApiModels.EventRequest request) {
        return service.create(request);
    }

    @PutMapping("/{id}")
    public ApiModels.EventResponse update(
            @PathVariable long id,
            @Valid @RequestBody ApiModels.EventRequest request) {
        return service.update(id, request);
    }

    @GetMapping("/{id}/participants")
    public List<ApiModels.PaymentResponse> participants(
            @PathVariable long id,
            @RequestParam(required = false) Long classId) {
        return service.participants(id, classId);
    }
}
