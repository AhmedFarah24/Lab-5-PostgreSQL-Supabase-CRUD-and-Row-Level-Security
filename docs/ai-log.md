# Lab 5 – AI Collaboration Log

**Team:** Aster  
**Student:** Ahmed Farah  
**Partner:** Tariq Alam

## AI Tools Used

ChatGPT and Google Gemini through Google AI Studio.

## Prompt

Review my PostgreSQL database and Row-Level Security plan as a defensive database engineer. Identify risks involving ownership, privilege escalation, validation, and cascade behavior. Recommend improvements and provide security tests using placeholders for credentials.

## ChatGPT Feedback

I used ChatGPT to help create my database tables, SQL migration, seed data, security policies, and API routes. ChatGPT recommended using RLS to prevent unauthorized access and keeping secret credentials out of GitHub.

## Gemini Feedback

Gemini explained that API validation alone is not enough to protect a database. It recommended enabling RLS on every table, restricting ownership changes, preventing users from approving their own properties, and using database constraints.

## Accepted Recommendations

I agreed with using RLS on all five tables, restricting access based on ownership, validating property information, and keeping service-role credentials separate from regular user requests. These protections are included in my implementation.

## Rejected Recommendations

I decided not to copy Gemini's entire SQL solution because some of its column names were different from my existing database. I also kept inquiries restricted to authenticated users instead of allowing anonymous submissions.

## Verification

- Public users could view four approved properties.
- Public users could not view unapproved properties.
- Public users could view two active sponsors.
- Inactive sponsors were hidden.
- Unauthorized property updates affected zero rows.
- The service role could view all five properties.
- Unauthorized POST requests returned 401.
- The website successfully displayed database records.
- The Next.js production build passed.

The successful authenticated POST and owner update tests still need final verification.

## Commit

Final implementation commit: pending.
