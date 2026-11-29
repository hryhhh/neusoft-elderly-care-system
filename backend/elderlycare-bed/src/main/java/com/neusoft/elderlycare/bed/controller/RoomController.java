package com.neusoft.elderlycare.bed.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import com.baomidou.mybatisplus.extension.service.IService;
import com.neusoft.elderlycare.controller.BaseCrudController;
import com.neusoft.elderlycare.entity.Room;
import com.neusoft.elderlycare.service.impl.RoomServiceImpl;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/rooms")
@RequiredArgsConstructor
@Tag(name = "房间管理", description = "房间管理 CRUD")
@PreAuthorize("hasAnyRole('ADMIN','MANAGER','SUPERVISOR')")
public class RoomController extends BaseCrudController<Room> {
    private final RoomServiceImpl roomService;

    @Override
    protected IService<Room> service() {
        return roomService;
    }
}
