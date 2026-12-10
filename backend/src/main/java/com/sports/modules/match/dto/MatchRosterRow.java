package com.sports.modules.match.dto;

import com.alibaba.excel.annotation.ExcelProperty;
import lombok.Data;

@Data
public class MatchRosterRow {
    @ExcelProperty(value = "学号", index = 0)
    private String studentNo;
    @ExcelProperty(value = "姓名", index = 1)
    private String name;
    @ExcelProperty(value = "队名", index = 2)
    private String teamName;
}
