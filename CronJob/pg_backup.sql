--
-- PostgreSQL database dump
--

\restrict kQi1XVUdO62E6NoyyzhvxW6Q8sYAAB8KzvxSSYVAE7g7vM9g7DfHgJY6wYaVpa4

-- Dumped from database version 16.16 (Debian 16.16-1.pgdg13+1)
-- Dumped by pg_dump version 16.16 (Debian 16.16-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: notes; Type: TABLE; Schema: public; Owner: notes
--

CREATE TABLE public.notes (
    id integer NOT NULL,
    title text NOT NULL,
    content text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.notes OWNER TO notes;

--
-- Name: notes_id_seq; Type: SEQUENCE; Schema: public; Owner: notes
--

CREATE SEQUENCE public.notes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notes_id_seq OWNER TO notes;

--
-- Name: notes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: notes
--

ALTER SEQUENCE public.notes_id_seq OWNED BY public.notes.id;


--
-- Name: notes id; Type: DEFAULT; Schema: public; Owner: notes
--

ALTER TABLE ONLY public.notes ALTER COLUMN id SET DEFAULT nextval('public.notes_id_seq'::regclass);


--
-- Data for Name: notes; Type: TABLE DATA; Schema: public; Owner: notes
--

COPY public.notes (id, title, content, created_at) FROM stdin;
1	Hey there!	Heyya!	2026-12-25 05:29:40.916503
2	Hello!	Hello	2026-12-25 05:29:56.018495
3	Dont write !	dont!!	2026-12-25 05:42:08.353261
5	Yay! You made it	Yeahhh	2026-12-25 13:21:22.712365
\.


--
-- Name: notes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: notes
--

SELECT pg_catalog.setval('public.notes_id_seq', 5, true);


--
-- Name: notes notes_pkey; Type: CONSTRAINT; Schema: public; Owner: notes
--

ALTER TABLE ONLY public.notes
    ADD CONSTRAINT notes_pkey PRIMARY KEY (id);


--
-- PostgreSQL database dump complete
--

\unrestrict kQi1XVUdO62E6NoyyzhvxW6Q8sYAAB8KzvxSSYVAE7g7vM9g7DfHgJY6wYaVpa4

