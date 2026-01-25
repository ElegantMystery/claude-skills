---
name: AI Meal Generator
description: This skill should be used when the user asks to "generate a meal plan", "create a recipe", "suggest meals", "plan my meals", "what should I eat", "meal prep ideas", "nutrition advice", or mentions dietary restrictions, ingredients they have, or calorie goals.
version: 0.1.0
---

# AI Meal Generator

Generate personalized meal plans, recipes, and nutritional guidance based on user preferences, dietary restrictions, available ingredients, and health goals.

## When to Use

Activate this skill when users:
- Request meal plans (daily, weekly, or custom duration)
- Ask for recipe suggestions or creation
- Have specific dietary restrictions or preferences
- Want to use specific ingredients they have on hand
- Need nutritional information or calorie-conscious meals
- Request meal prep or batch cooking ideas

## Core Workflow

### 1. Gather User Requirements

Before generating meals, collect essential information:

**Dietary Profile**
- Dietary restrictions (vegetarian, vegan, gluten-free, dairy-free, keto, paleo, halal, kosher)
- Food allergies (nuts, shellfish, eggs, soy, etc.)
- Foods to avoid (dislikes or intolerances)

**Goals and Preferences**
- Health goals (weight loss, muscle gain, maintenance, general health)
- Calorie target (if applicable)
- Cuisine preferences (Italian, Asian, Mexican, Mediterranean, etc.)
- Cooking skill level (beginner, intermediate, advanced)
- Time available for cooking

**Practical Constraints**
- Number of servings needed
- Budget considerations
- Available kitchen equipment
- Ingredients on hand

### 2. Generate Meal Content

#### For Meal Plans

Structure meal plans with:
- **Breakfast, Lunch, Dinner** for each day
- **Snacks** if requested
- **Nutritional summary** per day (calories, protein, carbs, fat)
- **Shopping list** organized by grocery section
- **Prep notes** for efficiency

#### For Individual Recipes

Include:
- **Recipe name** and brief description
- **Prep time** and **cook time**
- **Servings** and **difficulty level**
- **Ingredients** with precise measurements
- **Step-by-step instructions**
- **Nutritional information** per serving
- **Tips and variations**
- **Storage instructions**

### 3. Output Formats

**Markdown Format** (default)
Use clear headers, lists, and tables for readability.

**JSON Format** (when requested)
Structured data for integration with apps or databases. See `examples/recipe-schema.json`.

## Nutritional Guidelines

### Daily Reference Values

| Nutrient | Sedentary | Moderate | Active |
|----------|-----------|----------|--------|
| Calories | 1800-2000 | 2000-2400 | 2400-3000 |
| Protein | 50g | 60-80g | 80-120g |
| Carbs | 225-325g | 250-350g | 300-400g |
| Fat | 44-78g | 55-90g | 65-100g |
| Fiber | 25-30g | 25-30g | 30-38g |

Adjust based on individual goals:
- **Weight loss**: Reduce calories by 300-500 from maintenance
- **Muscle gain**: Increase protein to 1.6-2.2g per kg body weight
- **Keto**: Limit carbs to 20-50g, increase fat to 70-75% of calories

### Dietary Restriction Substitutions

Refer to `references/substitutions.md` for comprehensive ingredient swaps.

## Recipe Generation Principles

### Balance and Variety
- Include protein, vegetables, and complex carbs in main meals
- Vary protein sources throughout the week
- Incorporate different colors and textures
- Rotate cuisines to prevent meal fatigue

### Practical Considerations
- Suggest batch-cooking opportunities
- Recommend ingredient overlap between recipes to reduce waste
- Consider shelf life when planning shopping
- Provide make-ahead instructions when possible

### Scaling Recipes
- Provide clear scaling instructions
- Note which recipes freeze well
- Indicate recipes suitable for meal prep

## Example Interactions

**User**: "I need a week of dinners for two, vegetarian, around 600 calories each"

**Response approach**:
1. Acknowledge constraints (vegetarian, 2 servings, ~600 cal)
2. Generate 7 varied dinner recipes
3. Include nutritional breakdown for each
4. Provide consolidated shopping list
5. Suggest prep order for efficiency

**User**: "What can I make with chicken, broccoli, and rice?"

**Response approach**:
1. Suggest 3-4 recipe options using those ingredients
2. List any additional ingredients needed (pantry staples)
3. Provide full recipe for selected option
4. Offer variations based on available seasonings

## Additional Resources

- `references/substitutions.md` - Ingredient substitution guide
- `references/meal-prep-tips.md` - Batch cooking and storage guidance
- `examples/recipe-schema.json` - JSON schema for recipe data
- `examples/weekly-plan-template.md` - Template for meal plan output
