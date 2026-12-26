.pragma library


//
//*****************************请注意下面的函数只适用与pydantic生成的task的参数
//

/**
 * 解析ref的最后一个Name
 * @param {String} ref
 * @returns {String}
 */
function parseRef(ref){
    return ref.substring(ref.lastIndexOf('/') + 1)
}


/**
 * 解析出某个group的参数组，
 * @param {Object} definitions
 * @param {string} group
 * @returns {Array} -
 */
function parseArgument(definitions, group){
    if(!(group in definitions)){
        return null
    }
    const result = []
    const pro = definitions[group]["properties"]
    for(const key in pro){
        const arg = {}
        const argName = pro[key]

        arg["name"] = key

        if("title" in argName){
            arg["title"] = argName.title
        }else{

        }

        if("description" in argName){
            arg["description"] = argName.description
        }else{
            // 没有帮助就没有帮助
        }

        if("default" in argName){
            arg["default"] = argName["default"]
        }else{
            console.error(arg["title"], 'have not default')
        }

        const ref = argName.$ref || (argName.allOf && argName.allOf[0].$ref)
        const definition = ref && definitions[parseRef(ref)]
        if(definition && Array.isArray(definition.enum)){
            arg.type = "enum"
            arg.title = arg.title || definition.title || parseRef(ref)
            arg.options = definition.enum
        }else{
            const typedAlternative = argName.anyOf && argName.anyOf.find(option => option.type && option.type !== "null")
            arg.type = argName.type || (typedAlternative && typedAlternative.type)
        }

        result.push(arg)

    }
    return result
}

/**
 * 合并某个group的参数组，
 * @param {Object} argument
 * @param {Object} values
 * @returns {Object} - 就是添加了value这个一个值
 */
function mergeArgument(argument, values){
    for(let key in argument){
        const name = argument[key].name
        if(name in values){
            argument[key]["value"] = values[name]
        }
    }
    return argument
}
