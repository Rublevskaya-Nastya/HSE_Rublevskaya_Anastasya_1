CREATE TABLE court_district (
    district_id SERIAL PRIMARY KEY,
    district_name VARCHAR(200) NOT NULL UNIQUE,
    region VARCHAR(150) NOT NULL
);

CREATE TABLE court (
    court_id SERIAL PRIMARY KEY,
    district_id INTEGER NOT NULL REFERENCES court_district(district_id),
    court_name VARCHAR(250) NOT NULL,
    address VARCHAR(300)
);

CREATE TABLE case_category (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(150) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE person (
    person_id SERIAL PRIMARY KEY,
    full_name VARCHAR(250) NOT NULL,
    birth_date DATE NOT NULL,
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(30) UNIQUE,
    passport_number VARCHAR(30) UNIQUE
);

CREATE TABLE legal_entity (
    legal_entity_id SERIAL PRIMARY KEY,
    company_name VARCHAR(300) NOT NULL,
    inn VARCHAR(12) UNIQUE,
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(30) UNIQUE,
    address VARCHAR(300)
);

CREATE TABLE judge (
    judge_id SERIAL PRIMARY KEY,
    person_id INTEGER NOT NULL UNIQUE REFERENCES person(person_id),
    court_id INTEGER NOT NULL REFERENCES court(court_id),
    position VARCHAR(100) NOT NULL DEFAULT 'Судья',
    appointment_date DATE NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE party_side (
    side_id SERIAL PRIMARY KEY,
    side_name VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO party_side (side_name) VALUES
('Истец'),
('Ответчик'),
('Третье лицо'),
('Представитель'),
('Свидетель');

CREATE TABLE participant_role (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(100) NOT NULL UNIQUE
);

INSERT INTO participant_role (role_name) VALUES
('Истец'),
('Ответчик'),
('Адвокат'),
('Представитель'),
('Свидетель'),
('Эксперт');

CREATE TABLE case_status (
    status_id SERIAL PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO case_status (status_name) VALUES
('Зарегистрировано'),
('В рассмотрении'),
('Рассмотрено'),
('Закрыто'),
('Снято с рассмотрения');

CREATE TABLE decision_type (
    decision_type_id SERIAL PRIMARY KEY,
    decision_name VARCHAR(100) NOT NULL UNIQUE,
    is_successful_for_claimant BOOLEAN NOT NULL DEFAULT FALSE
);

INSERT INTO decision_type (decision_name, is_successful_for_claimant) VALUES
('Иск удовлетворён', TRUE),
('Иск отклонён', FALSE),
('Дело прекращено', FALSE),
('Мировое соглашение', FALSE),
('Решение отменено', FALSE);

CREATE TABLE document_type (
    document_type_id SERIAL PRIMARY KEY,
    type_name VARCHAR(150) NOT NULL UNIQUE
);

INSERT INTO document_type (type_name) VALUES
('Исковое заявление'),
('Определение'),
('Решение'),
('Приказ'),
('Апелляционная жалоба'),
('Заключение эксперта'),
('Иной документ');

CREATE TABLE court_case (
    case_id SERIAL PRIMARY KEY,
    case_number VARCHAR(50) NOT NULL UNIQUE,
    category_id INTEGER NOT NULL REFERENCES case_category(category_id),
    court_id INTEGER NOT NULL REFERENCES court(court_id),
    status_id INTEGER NOT NULL REFERENCES case_status(status_id),
    filing_date DATE NOT NULL,
    closing_date DATE,
    subject TEXT NOT NULL,
    CHECK (closing_date IS NULL OR closing_date >= filing_date)
);

CREATE TABLE case_party (
    case_party_id SERIAL PRIMARY KEY,
    case_id INTEGER NOT NULL REFERENCES court_case(case_id) ON DELETE CASCADE,
    person_id INTEGER REFERENCES person(person_id) ON DELETE CASCADE,
    legal_entity_id INTEGER REFERENCES legal_entity(legal_entity_id) ON DELETE CASCADE,
    side_id INTEGER NOT NULL REFERENCES party_side(side_id),
    role_id INTEGER NOT NULL REFERENCES participant_role(role_id),
    is_winner BOOLEAN,
    CHECK (
        (person_id IS NOT NULL AND legal_entity_id IS NULL)
        OR
        (person_id IS NULL AND legal_entity_id IS NOT NULL)
    )
);

CREATE TABLE case_assignment (
    assignment_id SERIAL PRIMARY KEY,
    case_id INTEGER NOT NULL REFERENCES court_case(case_id) ON DELETE CASCADE,
    judge_id INTEGER NOT NULL REFERENCES judge(judge_id),
    assigned_date DATE NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE case_document (
    document_id SERIAL PRIMARY KEY,
    case_id INTEGER NOT NULL REFERENCES court_case(case_id) ON DELETE CASCADE,
    document_type_id INTEGER NOT NULL REFERENCES document_type(document_type_id),
    judge_id INTEGER REFERENCES judge(judge_id),
    document_title VARCHAR(300) NOT NULL,
    document_date DATE NOT NULL,
    file_url VARCHAR(500)
);

CREATE TABLE case_decision (
    decision_id SERIAL PRIMARY KEY,
    case_id INTEGER NOT NULL REFERENCES court_case(case_id) ON DELETE CASCADE,
    document_id INTEGER NOT NULL UNIQUE REFERENCES case_document(document_id) ON DELETE CASCADE,
    decision_type_id INTEGER NOT NULL REFERENCES decision_type(decision_type_id),
    judge_id INTEGER NOT NULL REFERENCES judge(judge_id),
    decision_date DATE NOT NULL,
    decision_text TEXT
);

INSERT INTO court_district (district_name, region) VALUES
('Пресненский районный суд', 'Москва'),
('Тверской районный суд', 'Москва');

INSERT INTO court (district_id, court_name, address) VALUES
(1, 'Пресненский районный суд города Москвы', 'г. Москва, ул. 1905 года, 8'),
(2, 'Тверской районный суд города Москвы', 'г. Москва, ул. Б. Никитская, 17');

INSERT INTO case_category (category_name, description) VALUES
('Гражданские дела', 'Споры между гражданами и организациями'),
('Уголовные дела', 'Дела о преступлениях'),
('Административные дела', 'Споры с государственными органами');

INSERT INTO person (full_name, birth_date, email, phone, passport_number) VALUES
('Иванов Иван Иванович', '1980-05-12', 'ivanov@example.com', '+79001234567', '4509123456'),
('Петрова Анна Сергеевна', '1990-11-23', 'petrova@example.com', '+79007654321', '4509876543'),
('Сидоров Пётр Николаевич', '1975-02-01', 'sidorov@example.com', '+79005554433', '4509111222');

INSERT INTO legal_entity (company_name, inn, email, phone, address) VALUES
('ООО ТехноСервис', '7701234567', 'info@technoservice.ru', '+74951234567', 'г. Москва, ул. Ленина, 1'),
('АО СтройИнвест', '7707654321', 'contact@stroyinvest.ru', '+74957654321', 'г. Москва, ул. Строителей, 10');

INSERT INTO judge (person_id, court_id, position, appointment_date) VALUES
(1, 1, 'Судья', '2015-06-01'),
(2, 2, 'Судья', '2018-09-15');

INSERT INTO court_case
(case_number, category_id, court_id, status_id, filing_date, closing_date, subject)
VALUES
('02-1234/2026', 1, 1, 4, '2026-01-10', '2026-03-15', 'О взыскании задолженности'),
('02-5678/2026', 1, 2, 2, '2026-04-01', NULL, 'О защите прав потребителя'),
('02-9012/2026', 3, 1, 3, '2025-12-01', '2026-02-20', 'Об оспаривании штрафа');

INSERT INTO case_party
(case_id, person_id, side_id, role_id, is_winner)
VALUES
(1, 2, 1, 1, TRUE),
(1, 3, 2, 2, FALSE),
(2, 2, 1, 1, NULL),
(2, 3, 2, 2, NULL),
(3, 2, 1, 1, FALSE),
(3, 3, 2, 2, TRUE);

INSERT INTO case_assignment (case_id, judge_id, assigned_date) VALUES
(1, 1, '2026-01-12'),
(2, 2, '2026-04-03'),
(3, 1, '2025-12-03');

INSERT INTO case_document
(case_id, document_type_id, judge_id, document_title, document_date, file_url)
VALUES
(1, 1, 1, 'Исковое заявление о взыскании задолженности', '2026-01-10', 'https://example.com/doc1.pdf'),
(1, 3, 1, 'Решение суда по делу 02-1234/2026', '2026-03-15', 'https://example.com/doc2.pdf'),
(3, 3, 1, 'Решение суда по делу 02-9012/2026', '2026-02-20', 'https://example.com/doc3.pdf');

INSERT INTO case_decision
(case_id, document_id, decision_type_id, judge_id, decision_date, decision_text)
VALUES
(1, 2, 1, 1, '2026-03-15', 'Иск удовлетворить полностью.'),
(3, 3, 2, 1, '2026-02-20', 'В удовлетворении требований отказать.');

SELECT * FROM court_case;
