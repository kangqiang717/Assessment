package com.assessment.schedule;

public interface ScheduledTaskHandler {

    String taskCode();

    String execute() throws Exception;
}
