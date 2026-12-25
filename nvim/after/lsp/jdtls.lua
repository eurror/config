local lombok_dir = vim.fs.normalize('~/.m2/repository/org/projectlombok/lombok')

---@param version string|vim.Version
---@return string
local function lombok_jar(version)
  return ('%s/%s/lombok-%s.jar'):format(lombok_dir, version, version)
end

local versions = vim
  .iter(vim.fs.dir(lombok_dir))
  :filter(function(name)
    return vim.uv.fs_stat(lombok_jar(name)) ~= nil
  end)
  :map(function(name)
    return vim.version.parse(name)
  end)
  :totable()
local latest = vim.version.last(versions)

vim.env.JDTLS_JVM_ARGS = '-Xmx4096m'
if latest then
  vim.env.JDTLS_JVM_ARGS = vim.env.JDTLS_JVM_ARGS .. ' -javaagent:' .. lombok_jar(latest)
else
  vim.notify('jdtls: no Lombok in ' .. lombok_dir, vim.log.levels.WARN)
end

return {
  cmd_env = { JAVA_HOME = '/usr/lib/jvm/java-25-openjdk' },
  settings = {
    java = {
      configuration = {
        runtimes = {
          { name = 'JavaSE-17', path = '/usr/lib/jvm/java-17-openjdk' },
          { name = 'JavaSE-21', path = '/usr/lib/jvm/java-21-openjdk', default = true },
          { name = 'JavaSE-25', path = '/usr/lib/jvm/java-25-openjdk' },
        },
      },
    },
  },
}
