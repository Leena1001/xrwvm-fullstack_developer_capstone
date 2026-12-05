# Best Cars Dealership: Full Stack Developer Capstone Project

**Project name:** Best Cars Dealership Review Portal

A national car dealership web application built for the IBM Full Stack Software Developer capstone. Visitors can browse dealerships across the United States, filter them by state and read customer reviews. Registered users can log in and post their own reviews, and every review is analysed for sentiment (positive, neutral or negative).

## Architecture

| Part | Technology | Purpose |
|---|---|---|
| Web app and API gateway | Django (Python) | Pages, users, login/logout/register, car makes and models, proxy to the services below |
| Frontend | React | Dealers list, dealer details with reviews, post review, login and register pages |
| Dealers and reviews service | Node.js, Express, MongoDB | Stores and serves dealerships and reviews |
| Sentiment analyzer | Flask + NLTK VADER on IBM Code Engine | Classifies review text as positive, neutral or negative |
| Deployment | Docker, Kubernetes | Runs the Django application in containers |
| CI | GitHub Actions | Lints all Python and JavaScript files on every push |

## Main features

- About Us and Contact Us pages
- User registration, login and logout
- List of all dealerships, filter by state, dealer details page
- Reviews with sentiment icons, and a page for logged-in users to post a review
- Car makes and models managed through the Django admin site
