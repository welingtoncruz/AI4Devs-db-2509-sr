-- CreateIndex
CREATE INDEX "Education_candidateId_idx" ON "Education"("candidateId");

-- CreateIndex
CREATE INDEX "Education_institution_idx" ON "Education"("institution");

-- CreateIndex
CREATE INDEX "WorkExperience_candidateId_idx" ON "WorkExperience"("candidateId");

-- CreateIndex
CREATE INDEX "WorkExperience_company_idx" ON "WorkExperience"("company");

-- CreateIndex
CREATE INDEX "WorkExperience_position_idx" ON "WorkExperience"("position");

-- CreateIndex
CREATE INDEX "application_candidate_id_application_date_idx" ON "application"("candidate_id", "application_date");

-- CreateIndex
CREATE INDEX "application_candidate_id_status_idx" ON "application"("candidate_id", "status");

-- CreateIndex
CREATE INDEX "application_candidate_id_updated_at_idx" ON "application"("candidate_id", "updated_at" DESC);

-- CreateIndex
CREATE INDEX "application_status_application_date_idx" ON "application"("status", "application_date");

-- CreateIndex
CREATE INDEX "application_status_application_date_updated_at_idx" ON "application"("status", "application_date", "updated_at");

-- CreateIndex
CREATE INDEX "application_position_id_status_application_date_idx" ON "application"("position_id", "status", "application_date");

-- CreateIndex
CREATE INDEX "application_position_id_status_updated_at_idx" ON "application"("position_id", "status", "updated_at");

-- CreateIndex
CREATE INDEX "employee_company_id_is_active_role_idx" ON "employee"("company_id", "is_active", "role");

-- CreateIndex
CREATE INDEX "interview_interview_date_result_idx" ON "interview"("interview_date", "result");

-- CreateIndex
CREATE INDEX "interview_application_id_interview_date_result_idx" ON "interview"("application_id", "interview_date", "result");

-- CreateIndex
CREATE INDEX "idx_interview_app_date_desc" ON "interview"("application_id", "interview_date" DESC);

-- CreateIndex
CREATE INDEX "idx_interview_app_score_asc" ON "interview"("application_id", "score");

-- CreateIndex
CREATE INDEX "idx_interview_app_score_desc" ON "interview"("application_id", "score" DESC);

-- CreateIndex
CREATE INDEX "interview_employee_id_interview_date_idx" ON "interview"("employee_id", "interview_date");

-- CreateIndex
CREATE INDEX "interview_employee_id_interview_date_result_idx" ON "interview"("employee_id", "interview_date", "result");

-- CreateIndex
CREATE INDEX "position_status_is_visible_application_deadline_idx" ON "position"("status", "is_visible", "application_deadline");

-- CreateIndex
CREATE INDEX "position_status_is_visible_location_idx" ON "position"("status", "is_visible", "location");

-- CreateIndex
CREATE INDEX "position_status_is_visible_created_at_idx" ON "position"("status", "is_visible", "created_at" DESC);

-- CreateIndex
CREATE INDEX "position_company_id_status_is_visible_idx" ON "position"("company_id", "status", "is_visible");
