/// Industry chosen during setup; it decides the suggested customer stages.
enum OnboardingIndustry { realEstate, clinics, education, other }

/// How a new customer is handed to the sales team.
enum AssignmentMethod { instant, roundRobin, manual, leastBusy }

/// How the month's deals goal is split over the sales advisors.
enum GoalSplit { perAdvisor, equalSplit }

/// Role given to a team member during setup.
enum TeamRole { manager, advisor, assistant }
