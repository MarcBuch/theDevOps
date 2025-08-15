#!/usr/bin/env zx

import { YamlValidationError } from './errorTypes.mjs';

// The API token for Snyk, retrieved from the environment variable SNYK_API_TOKEN.
const apiToken = process.env.SNYK_API_TOKEN;

if (!apiToken) {
  console.error('SNYK_API_TOKEN is not set');
  process.exit(1);
}

/**
 * Validates the input object for required YAML fields and their types.
 * Throws a YamlValidationError if any validation fails.
 *
 * @param {Object} input - The input object to validate.
 * @param {string} input.projectName - The name of the project.
 * @param {string} input.projectNames - A list of project names to search for in Snyk.
 * @param {string} input.snykOrg - The Snyk organization.
 * @param {string} input.projectOwner - The email of the project owner.
 * @param {string} input.environment - The environment type (internal, external, frontend, backend, mobile, saas, on-prem, hosted, distributed).
 * @param {string} input.businessCriticality - The business criticality (low, medium, high).
 * @param {string} input.lifecycle - The lifecycle stage (development, production, deprecated).
 * @param {Array<string|Object>} input.tags - The tags associated with the project.
 * @throws {YamlValidationError} If any required field is missing, has an invalid type, or fails specific validation rules.
 */
function validateYamlInput(input) {
  const requiredFields = {
    projectName: 'string',
    // projectNames: 'object', not required
    snykOrg: 'string',
    projectOwner: 'string',
    environment: 'string',
    businessCriticality: 'string',
    lifecycle: 'string',
    tags: 'object',
  };

  // Check if all required fields are present and have correct types
  for (const [field, type] of Object.entries(requiredFields)) {
    if (!(field in input)) {
      throw new YamlValidationError(field, 'MissingField');
    }
    if (typeof input[field] !== type) {
      throw new YamlValidationError(
        field,
        'InvalidType',
        `Expected ${type}, got ${typeof input[field]}`
      );
    }
  }

  // Merge projectName into projectNames if both are present.
  if (input.projectName && input.projectNames) {
    if (!input.projectNames.includes(input.projectName)) {
      input.projectNames.push(input.projectName);
    }
    delete input.projectName;
  }

  // Validate snykOrg
  const validOrgs = [
    'sartorius',
    'sartorius-bps',
    'sartorius-bps-royston',
    'sartorius-bps-umetrics',
    'sartorius-lps',
    'sartorius-sandbox',
    'sartorius-sca',
  ];
  if (!validOrgs.includes(input.snykOrg)) {
    throw new YamlValidationError(
      'snykOrg',
      'InvalidValue',
      `Must be one of: ${validOrgs.join(', ')}`
    );
  }

  // Validate projectOwner email
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!emailRegex.test(input.projectOwner)) {
    throw new YamlValidationError(
      'projectOwner',
      'InvalidFormat',
      'Invalid email format'
    );
  }

  // Validate environment
  const validEnvironments = [
    'internal',
    'external',
    'frontend',
    'backend',
    'mobile',
    'saas',
    'on-prem',
    'hosted',
    'distributed',
  ];
  const environment = input.environment.split(',');

  if (!environment.every((env) => validEnvironments.includes(env))) {
    throw new YamlValidationError(
      'environment',
      'InvalidValue',
      `Must be one of: ${validEnvironments.join(', ')}`
    );
  }

  // Validate businessCriticality
  const validCriticalities = ['low', 'medium', 'high'];
  if (!validCriticalities.includes(input.businessCriticality)) {
    throw new YamlValidationError(
      'businessCriticality',
      'InvalidValue',
      `Must be one of: ${validCriticalities.join(', ')}`
    );
  }

  // Validate lifecycle
  const validLifecycles = ['development', 'production', 'deprecated'];
  if (!validLifecycles.includes(input.lifecycle)) {
    throw new YamlValidationError(
      'lifecycle',
      'InvalidValue',
      `Must be one of: ${validLifecycles.join(', ')}`
    );
  }

  // Validate tags
  if (!Array.isArray(input.tags) || input.tags.length === 0) {
    throw new YamlValidationError(
      'tags',
      'InvalidValue',
      'Tags must be a non-empty array'
    );
  }

  // Tags can either be an array of string or an array of objects with key-value pairs
  for (const tag of input.tags) {
    if (typeof tag !== 'object') {
      if (typeof tag !== 'string') {
        throw new YamlValidationError(
          'tags',
          'InvalidValue',
          'Each tag must either be a string of key=value or be an object with exactly one key-value pair'
        );
      }
    }
  }
}

/**
 * Fetches the Snyk organization ID based on the provided organization name.
 *
 * @param {string} orgName - The name of the Snyk organization.
 * @returns {Promise<string>} - A promise that resolves to the Snyk organization ID.
 * @throws {Error} - Throws an error if the request fails or if the organization is not found.
 */
async function getSnykOrgId(orgName) {
  const response = await fetch('https://api.snyk.io/v1/orgs', {
    headers: { Authorization: `token ${apiToken}` },
  });

  if (!response.ok) {
    throw new Error(
      `Failed to get Snyk orgs: ${response.status} ${response.statusText}`
    );
  }

  const data = await response.json();

  if (!data.orgs || data.orgs.length === 0) {
    throw new Error(`Failed to get Snyk orgs: Returned data is empty`);
  }

  return data.orgs.find(
    (org) => org.name.toLowerCase() === orgName.toLowerCase()
  ).id;
}

/**
 * Fetches the Snyk member ID for a given organization and email.
 *
 * @param {string} orgId - The ID of the Snyk organization.
 * @param {string} email - The email of the member to find.
 * @returns {Promise<string|null>} - A promise that resolves to the member ID if found, or null if not found.
 * @throws {Error} - Throws an error if the request fails or if the returned data is empty.
 */
async function getSnykMember(orgId, email) {
  // https://snyk.docs.apiary.io/#reference/organizations/members-in-organization/list-members
  const response = await fetch(`https://api.snyk.io/v1/org/${orgId}/members`, {
    headers: { Authorization: `token ${apiToken}` },
  });

  if (!response.ok) {
    throw new Error(
      `Failed to get Snyk members: ${response.status} ${response.statusText}`
    );
  }

  const data = await response.json();

  if (!data || data.length === 0) {
    throw new Error(`Failed to get Snyk members: Returned data is empty`);
  }

  const member = data.find(
    (member) => member.email.toLowerCase() === email.toLowerCase()
  );
  return member ? member.id : null;
}

/**
 * Fetches project IDs from Snyk for a given organization and project name prefix.
 *
 * @param {string} orgId - The ID of the Snyk organization.
 * @param {string} name - The prefix of the project names to search for.
 * @returns {Promise<Array>} A promise that resolves to an array of project data.
 * @throws {Error} If the request fails or the returned data is empty.
 */
async function getProjectIds(orgId, name) {
  if (!name) {
    throw new Error('getProjectIds project name is undefined');
  }
  if (!orgId) {
    throw new Error('getProjectIds organization ID is undefined');
  }
  // https://apidocs.snyk.io/?version=2024-06-21#get-/orgs/-org_id-/projects
  const url = `https://api.snyk.io/rest/orgs/${orgId}/projects?names_start_with=${encodeURIComponent(
    name
  )}&version=2024-06-21`;
  const response = await fetch(url, {
    headers: { Authorization: `token ${apiToken}` },
  });

  if (!response.ok) {
    throw new Error(
      `Failed to get Snyk projects: ${response.status} ${response.statusText}`
    );
  }

  var data;
  try {
    data = await response.json();
  } catch (error) {
    throw new Error(`getProjectIds ${error}`);
  }

  if (!data.data || data.data.length === 0) {
    throw new Error(`Failed to get Snyk projects: Returned data is empty`);
  }

  return data.data;
}

/**
 * Converts an array of tags into an array of objects with key-value pairs.
 *
 * Tags can be either strings in the format "key=value" or objects with a single key-value pair.
 *
 * @param {Array<string|Object>} tags - The array of tags to convert.
 * @returns {Array<Object>} An array of objects with key-value pairs.
 * @throws {Error} If a tag object contains more than one key-value pair.
 */
function convertTags(tags) {
  return tags.map((tag) => {
    // Tags can be strings of key-value pairs separated by '='.
    // Example: - department=it
    // So we have to split the string into key and value.
    if (typeof tag === 'string') {
      const [key, value] = tag.split('=');
      return { key, value };
    }

    // Tags can also be objects with key-value pairs, where the key is the tag name and the value is the tag value.
    // Example: - department: it
    // So we have to map the object to a key-value pair.
    if (typeof tag === 'object') {
      const keys = Object.keys(tag);
      if (keys.length !== 1) {
        throw new Error(
          `Each tag must either be a string of key=value or be an object with exactly one key-value pair`
        );
      }
      return { key: keys[0], value: tag[keys[0]] };
    }
    return tag;
  });
}

/**
 * Updates a Snyk project with the provided data.
 *
 * @param {string} orgId - The ID of the organization.
 * @param {string} projectId - The ID of the project to update.
 * @param {string} ownerId - The ID of the owner to associate with the project.
 * @param {Object} data - The data to update the project with.
 * @param {string} data.businessCriticality - The business criticality of the project.
 * @param {string} data.environment - The environment of the project.
 * @param {string} data.lifecycle - The lifecycle of the project.
 * @param {Array<string>} data.tags - The tags associated with the project.
 * @throws {Error} If the update request fails or the response data is empty.
 * @returns {Promise<void>} A promise that resolves when the project is successfully updated.
 */
async function updateProject(orgId, projectId, ownerId, data) {
  // https://apidocs.snyk.io/?version=2024-06-21#patch-/orgs/-org_id-/projects/-project_id-
  const response = await fetch(
    `https://api.snyk.io/rest/orgs/${orgId}/projects/${projectId}?version=2024-06-21`,
    {
      method: 'PATCH',
      headers: {
        'Content-Type': 'application/vnd.api+json',
        Accept: 'application/vnd.api+json',
        Authorization: `token ${apiToken}`,
      },
      body: JSON.stringify({
        data: {
          id: projectId,
          relationships: {
            owner: {
              data: {
                id: ownerId,
                type: 'user',
              },
            },
          },
          attributes: {
            business_criticality: [data.businessCriticality],
            environment: data.environment,
            lifecycle: [data.lifecycle],
            tags: convertTags(data.tags),
            test_frequency: 'daily',
          },
          type: 'project',
        },
      }),
    }
  );

  var body;
  try {
    body = await response.json();
  } catch (error) {
    throw new Error(`Failed to update Snyk project: ${error}`);
  }

  if (!body.data || !body.data.attributes) {
    console.error(
      `Failed to update Snyk project: Returned data contains an error`
    );

    body.errors.forEach((error) => {
      console.error(
        `Failed to update Snyk project: ${response.status} ${response.statusText} - ${error.detail}`
      );
    });
  }
  console.log(`Updated project ${body.data.attributes.name}`);
  return;
}

const main = async () => {
  // Look for the .snyk-tags file in the current directory. Can be .snyk-tags, .snyk-tags.yaml or .snyk-tags.yml.
  const filePaths = await glob('.snyk-tags*');
  if (filePaths.length === 0) {
    console.error('No .snyk-tags.yaml file found');
    process.exit(1);
  }

  const file = await fs.readFile(filePaths[0], 'utf8');
  const data = YAML.parse(file);

  // Check if the YAML file contains the new fields, if not, skip the update.
  if (!data.snykOrg && !data.projectOwner && !data.projectName) {
    console.error(
      'yaml file does not contain new fields, skipping\nMissing fields: snykOrg, projectOwner, projectName'
    );
    process.exit(0); // Exit with success because it is not an error. Just skipping.
  }

  // Validate the input data, if validation fails, exit with an error.
  validateYamlInput(data);

  // If data.environments is a string with multiple environments, split it into an array.
  if (typeof data.environment === 'string') {
    data.environment = data.environment.split(',');
  }

  const snykOrgId = await getSnykOrgId(data.snykOrg);
  const snykProjectOwnerId = await getSnykMember(snykOrgId, data.projectOwner);

  const snykProjectIds = await getProjectIds(
    snykOrgId,
    data.projectNames || data.projectName
  );

  await Promise.all(
    snykProjectIds.map(async (projectId) => {
      await updateProject(snykOrgId, projectId.id, snykProjectOwnerId, data);
    })
  );
};

main().catch(console.error);
